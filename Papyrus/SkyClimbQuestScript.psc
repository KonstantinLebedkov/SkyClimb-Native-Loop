Scriptname SkyClimbQuestScript extends Quest
; Compilation overlay: build.py replaces only Maintenance/OnUpdate and adds NL*.
; Other functions, properties and existing save variables come from the 2.0.1 PEX.
; Tools/apply_input_guard.py then adds the 2.1.1 OnKeyDown activation guards.

bool canParkour = false
bool couldParkourLastFrame = false
bool climbStarted = false
int parkourType = -1
float lastParkourPosX
float lastParkourPosY
float lastParkourPosZ

bool nlRecoveryPending = false
int nlRecoveryGeneration = 0
int nlRecoveryOwner = 0
int nlRecoveryAttempts = 0
int nlRecoveryReason = 0

Function Maintenance()
    nlRecoveryGeneration += 1
    If nlRecoveryGeneration <= 0
        nlRecoveryGeneration = 1
    EndIf
    nlRecoveryOwner = 0
    nlRecoveryPending = true
    nlRecoveryAttempts = 0
    nlRecoveryReason = 0
    SkyClimbIdleNative.Suspend()
    UnregisterForUpdate()
    lastParkourPosX = 0.0
    lastParkourPosY = 0.0
    lastParkourPosZ = 0.0
    couldParkourLastFrame = false
    canParkour = false
    climbStarted = false
    parkourType = -1
    UnregisterForAllKeys()
    If UseJumpKey
        RegisterForKey(Input.GetMappedKey("Jump"))
    Else
        RegisterForKey(ClimbKey)
    EndIf
    RegisterForModEvent("SkyClimbNativeTransition", "OnNativeTransition")
    RegisterForMenu("Journal Menu")
    RegisterForModEvent("SkyClimbNativeRecover", "OnNativeRecover")
    Debug.Trace("[SkyClimb NL] Recovery requested (package 2.0.2).")
    RegisterForSingleUpdate(0.5)
EndFunction

Event OnUpdate()
    If !nlRecoveryPending
        Return
    EndIf
    Int ticket = nlRecoveryGeneration
    If nlRecoveryOwner == ticket
        Return
    EndIf
    nlRecoveryOwner = ticket
    Bool complete = NLAttempt(ticket)
    If !NLCurrent(ticket)
        Return
    EndIf
    If complete
        UnregisterForUpdate()
        If !NLCurrent(ticket)
            Return
        EndIf
        nlRecoveryPending = false
        nlRecoveryOwner = 0
        SkyClimbIdleNative.Configure(vaultMarkerRef, medMarkerRef, highMarkerRef, indicatorRef, UseJumpKey, EnableVaulting, EnableLedges)
        If nlRecoveryGeneration == ticket && !nlRecoveryPending
            Debug.Trace("[SkyClimb NL] Recovery complete; creation passes=" + nlRecoveryAttempts)
        EndIf
    Else
        nlRecoveryOwner = 0
        RegisterForSingleUpdate(0.5)
    EndIf
EndEvent

Bool Function NLCurrent(Int ticket)
    Return nlRecoveryPending && nlRecoveryGeneration == ticket && nlRecoveryOwner == ticket
EndFunction

Bool Function NLValid(ObjectReference reference)
    If reference == None
        Return false
    EndIf
    Return !reference.IsDeleted()
EndFunction

Int Function NLMask()
    Int mask = 0
    If NLValid(vaultActivatorRef)
        mask += 1
    EndIf
    If NLValid(vaultMarkerRef)
        mask += 2
    EndIf
    If NLValid(medActivatorRef)
        mask += 4
    EndIf
    If NLValid(medMarkerRef)
        mask += 8
    EndIf
    If NLValid(highActivatorRef)
        mask += 16
    EndIf
    If NLValid(highMarkerRef)
        mask += 32
    EndIf
    If NLValid(indicatorRef)
        mask += 64
    EndIf
    Return mask
EndFunction

Function NLWait(Int reason, String detail)
    If nlRecoveryReason != reason
        nlRecoveryReason = reason
        Debug.Trace("[SkyClimb NL] Recovery waiting: " + detail)
    EndIf
EndFunction

ObjectReference Function NLResolve(ObjectReference existing, Form baseObject, Actor player, Int ticket)
    If NLValid(existing)
        Return existing
    EndIf
    If !NLCurrent(ticket) || baseObject == None
        Return None
    EndIf
    ObjectReference created = player.PlaceAtMe(baseObject, 1, true, false)
    If !NLCurrent(ticket)
        ; A superseded attempt must not publish a new reference into the new generation.
        If created != None
            created.DisableNoWait()
            created.Delete()
        EndIf
        Return None
    EndIf
    Return created
EndFunction

Bool Function NLAttempt(Int ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    Actor player = Game.GetPlayer()
    If player == None
        NLWait(1, "player unavailable")
        Return false
    EndIf
    If player.GetParentCell() == None
        NLWait(2, "player cell unavailable")
        Return false
    EndIf
    If !player.Is3DLoaded()
        NLWait(3, "player 3D unavailable")
        Return false
    EndIf
    If Utility.IsInMenuMode()
        NLWait(4, "menu mode")
        Return false
    EndIf
    If !NLCurrent(ticket)
        Return false
    EndIf
    nlRecoveryAttempts += 1
    ObjectReference resolved = NLResolve(vaultActivatorRef, vaultActivatorProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    vaultActivatorRef = resolved
    resolved = NLResolve(vaultMarkerRef, vaultMarkerProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    vaultMarkerRef = resolved
    resolved = NLResolve(medActivatorRef, medActivatorProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    medActivatorRef = resolved
    resolved = NLResolve(medMarkerRef, medMarkerProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    medMarkerRef = resolved
    resolved = NLResolve(highActivatorRef, highActivatorProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    highActivatorRef = resolved
    resolved = NLResolve(highMarkerRef, highMarkerProp, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    highMarkerRef = resolved
    resolved = NLResolve(indicatorRef, indicatorObject, player, ticket)
    If !NLCurrent(ticket)
        Return false
    EndIf
    indicatorRef = resolved
    Int mask = NLMask()
    If mask != 127
        NLWait(5, "incomplete objects; valid-mask=" + mask)
        Return false
    EndIf
    PO3_SKSEFunctions.SetLinkedRef(vaultActivatorRef, vaultMarkerRef)
    If !NLCurrent(ticket)
        Return false
    EndIf
    PO3_SKSEFunctions.SetLinkedRef(medActivatorRef, medMarkerRef)
    If !NLCurrent(ticket)
        Return false
    EndIf
    PO3_SKSEFunctions.SetLinkedRef(highActivatorRef, highMarkerRef)
    If !NLCurrent(ticket)
        Return false
    EndIf
    If vaultActivatorRef.GetLinkedRef() != vaultMarkerRef || medActivatorRef.GetLinkedRef() != medMarkerRef || highActivatorRef.GetLinkedRef() != highMarkerRef
        NLWait(6, "linked references incomplete")
        Return false
    EndIf
    If !NLCurrent(ticket)
        Return false
    EndIf
    ; No latent Disable/Wait: old attempts cannot resume after a newer repair completes.
    indicatorRef.DisableNoWait()
    If !NLCurrent(ticket)
        Return false
    EndIf
    If !indicatorRef.IsDisabled()
        NLWait(7, "indicator disable pending")
        Return false
    EndIf
    Return NLMask() == 127
EndFunction

ObjectReference Property highMarkerRef Auto Hidden
ObjectReference Property medMarkerRef Auto Hidden
ObjectReference Property vaultMarkerRef Auto Hidden
ObjectReference Property highActivatorRef Auto Hidden
ObjectReference Property medActivatorRef Auto Hidden
ObjectReference Property vaultActivatorRef Auto Hidden
Activator Property highActivatorProp Auto
Activator Property medActivatorProp Auto
Activator Property vaultActivatorProp Auto
Furniture Property highMarkerProp Auto
Furniture Property medMarkerProp Auto
Furniture Property vaultMarkerProp Auto
ObjectReference Property indicatorRef Auto Hidden
MiscObject Property indicatorObject Auto
Bool Property EnableLedges Auto
Bool Property EnableVaulting Auto
Bool Property UseJumpKey Auto
Int Property ClimbKey Auto
