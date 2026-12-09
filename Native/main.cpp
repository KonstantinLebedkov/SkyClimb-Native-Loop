#include <RE/Skyrim.h>
#include <SKSE/SKSE.h>
#include <atomic>
#include <chrono>
#include <mutex>
#include <thread>
#include <condition_variable>
#include "EpochGate.h"
#include "InputGuard.h"
#include <spdlog/sinks/basic_file_sink.h>
int UpdateParkourPoint(RE::StaticFunctionTag*,RE::TESObjectREFR*,RE::TESObjectREFR*,RE::TESObjectREFR*,RE::TESObjectREFR*,bool,bool,bool);
namespace {
std::shared_ptr<spdlog::logger> logFile;
std::condition_variable wake;
std::mutex mx;
RE::ObjectRefHandle refs[4];
bool configured=false;
ClimbCandidate candidate;
EpochGate gate;
bool jump=true,vault=true,ledge=true;
int action=0;
std::atomic_bool queued=false,active=false;
auto due=std::chrono::steady_clock::now();
bool Menu() {static REL::Relocation<bool(*)()> f{REL::ID(56833)};return f();}
ClimbInputState InputState() {
 auto ui=RE::UI::GetSingleton();auto controls=RE::ControlMap::GetSingleton();auto player=RE::PlayerCharacter::GetSingleton();
 ClimbInputState input;
 input.available=ui&&controls&&player&&player->GetParentCell()&&player->Is3DLoaded();
 if(!input.available)return input;
 input.menuMode=Menu();
 input.craftingMenu=ui->IsMenuOpen(RE::CraftingMenu::MENU_NAME);
 input.textInput=controls->GetRuntimeData().textEntryCount!=0;
 input.usingFurniture=static_cast<bool>(player->GetOccupiedFurniture());
 return input;
}
bool Free(RE::TESObjectREFR* v,RE::TESObjectREFR* m,RE::TESObjectREFR* h) {
 using Fn=bool(*)(void*,std::uint32_t,RE::TESObjectREFR*,bool);
 static REL::Relocation<Fn> f{REL::ID(56192)};
 return v&&m&&h&&!f(nullptr,0,v,false)&&!f(nullptr,0,m,false)&&!f(nullptr,0,h,false);
}
void Reset() { std::scoped_lock l(mx);configured=false;active=false;gate.Invalidate();candidate.Clear();wake.notify_all();for(auto& r:refs)r.reset(); }
void Configure(RE::StaticFunctionTag*,RE::TESObjectREFR* v,RE::TESObjectREFR* m,RE::TESObjectREFR* h,RE::TESObjectREFR* i,bool j,bool va,bool le) {
 std::scoped_lock l(mx);gate.Invalidate();candidate.Clear();
 configured=v&&m&&h&&i;active=configured;wake.notify_all();if(!configured)return;
 refs[0]=v->CreateRefHandle();refs[1]=m->CreateRefHandle();refs[2]=h->CreateRefHandle();refs[3]=i->CreateRefHandle();jump=j;vault=va;ledge=le;due=std::chrono::steady_clock::now();
}
void Suspend(RE::StaticFunctionTag*) {Reset();}
void Options(RE::StaticFunctionTag*,bool j,bool v,bool le){std::scoped_lock l(mx);jump=j;vault=v;ledge=le;}
int Claim(RE::StaticFunctionTag*) {
 std::scoped_lock l(mx);
 if(candidate.RejectBlocked(InputState()))return -1;
 if(!configured||!gate.Available()||!candidate.Ready())return -1;
 auto v=refs[0].get(),m=refs[1].get(),h=refs[2].get();if(!Free(v.get(),m.get(),h.get()))return -1;
 gate.Claim();if(logFile)logFile->info("Claim type={} gate.serial={}",candidate.type,gate.serial);return candidate.type;
}
bool ValidateClaim(RE::StaticFunctionTag*,int token) {
 std::scoped_lock l(mx);
 const bool current=gate.busy&&token==gate.serial;
 const bool allowed=candidate.Validate(gate,token,configured,InputState());
 if(current&&!allowed&&logFile)logFile->info("Claim cancelled before activation gate.serial={}",token);
 return allowed;
}
int ClaimToken(RE::StaticFunctionTag*){std::scoped_lock l(mx);return gate.busy?gate.serial:0;}
void Finish(RE::StaticFunctionTag*,int token){std::scoped_lock l(mx);if(token==gate.serial){gate.Finish(token);if(logFile)logFile->info("Finish gate.serial={}",gate.serial);}}
int Take(RE::StaticFunctionTag*,int token){std::scoped_lock l(mx);if(!gate.Take(token))return 0;const bool blocked=candidate.RejectBlocked(InputState());return blocked&&action==8?0:action;}
void Ack(RE::StaticFunctionTag*,int token){std::scoped_lock l(mx);gate.Ack(token);}
void Tick(){
 std::unique_lock l(mx);auto now=std::chrono::steady_clock::now();
 if(!configured||now<due)return;
 due=now+std::chrono::milliseconds(50);
 const bool blocked=candidate.RejectBlocked(InputState());
 if(!gate.Available())return;
 auto p=RE::PlayerCharacter::GetSingleton();auto camera=RE::Main::WorldRootCamera();
 if(!p||!p->GetParentCell()||!p->Is3DLoaded()||!camera)return;
 auto v=refs[0].get(),m=refs[1].get(),h=refs[2].get(),i=refs[3].get();
 if(!v||!m||!h||!i){configured=false;active=false;l.unlock();SKSE::ModCallbackEvent e{RE::BSFixedString("SkyClimbNativeRecover"),RE::BSFixedString(""),0,nullptr};SKSE::GetModCallbackEventSource()->SendEvent(&e);return;}
 if(!Free(v.get(),m.get(),h.get())){candidate.Clear();return;}
 if(!blocked)candidate.Observe(UpdateParkourPoint(nullptr,v.get(),m.get(),h.get(),i.get(),jump,vault,ledge));
 action=0;
 if(candidate.ready){if(i->IsDisabled())action=8;}
 else {if(!v->IsDisabled())action|=1;if(!m->IsDisabled())action|=2;if(!h->IsDisabled())action|=4;if(!i->IsDisabled())action|=16;}
 if(!action)return;
 gate.pending=true;int token=++gate.serial;l.unlock();
 SKSE::ModCallbackEvent e{RE::BSFixedString("SkyClimbNativeTransition"),RE::BSFixedString(""),static_cast<float>(token),nullptr};
 SKSE::GetModCallbackEventSource()->SendEvent(&e);
}
bool Register(RE::BSScript::IVirtualMachine* vm){
 vm->RegisterFunction("Suspend","SkyClimbIdleNative",Suspend);vm->RegisterFunction("Configure","SkyClimbIdleNative",Configure);vm->RegisterFunction("Options","SkyClimbIdleNative",Options);
 vm->RegisterFunction("Claim","SkyClimbIdleNative",Claim);vm->RegisterFunction("Finish","SkyClimbIdleNative",Finish);vm->RegisterFunction("ClaimToken","SkyClimbIdleNative",ClaimToken);
 vm->RegisterFunction("ValidateClaim","SkyClimbIdleNative",ValidateClaim);
 vm->RegisterFunction("Take","SkyClimbIdleNative",Take);vm->RegisterFunction("Ack","SkyClimbIdleNative",Ack);return true;
}
}
extern "C" __declspec(dllexport) constinit auto SKSEPlugin_Version=[]{SKSE::PluginVersionData v{};v.PluginVersion(REL::Version{2,1,1,0});v.PluginName("SkyClimbIdleNative");v.AuthorName("Local Skyrim Tools");v.UsesAddressLibrary();v.UsesUpdatedStructs();return v;}();
SKSEPluginLoad(const SKSE::LoadInterface* skse){
 if(!skse||skse->IsEditor())return false;
 const auto papyrus=static_cast<const SKSE::Impl::SKSEPapyrusInterface*>(skse->QueryInterface(SKSE::LoadInterface::kPapyrus));
 const auto task=static_cast<const SKSE::Impl::SKSETaskInterface*>(skse->QueryInterface(SKSE::LoadInterface::kTask));
 const auto messaging=static_cast<const SKSE::Impl::SKSEMessagingInterface*>(skse->QueryInterface(SKSE::LoadInterface::kMessaging));
 if(!papyrus||!papyrus->Register||!task||!task->AddTask||!messaging||!messaging->RegisterListener||!messaging->GetEventDispatcher)return false;
 SKSE::Init(skse,false);
 if(auto dir=SKSE::log::log_directory()){logFile=spdlog::basic_logger_mt("SkyClimbIdleNativeLoop",(*dir/"SkyClimbIdleNative.log").string(),true);logFile->flush_on(spdlog::level::info);logFile->info("SkyClimb native loop 2.1.1 loaded; crafting/text/furniture input guard; 50ms cadence; no Papyrus polling");}SKSE::GetPapyrusInterface()->Register(Register);
 SKSE::GetMessagingInterface()->RegisterListener([](SKSE::MessagingInterface::Message* m){if(m->type==SKSE::MessagingInterface::kPreLoadGame||m->type==SKSE::MessagingInterface::kNewGame)Reset();});
 std::thread([]{
  std::unique_lock lock(mx);
  for(;;){
   wake.wait(lock,[]{return active.load()&&!queued.load();});
   if(std::chrono::steady_clock::now()<due){const auto deadline=due;wake.wait_until(lock,deadline);continue;}
   if(queued.exchange(true))continue;
   lock.unlock();
   SKSE::GetTaskInterface()->AddTask([]{
    Tick();
    {std::scoped_lock done(mx);queued=false;}
    wake.notify_all();
   });
   lock.lock();
  }
 }).detach();return true;
}
