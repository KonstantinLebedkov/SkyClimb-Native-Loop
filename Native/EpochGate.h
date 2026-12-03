#pragma once
struct EpochGate {
 bool busy=false,pending=false,transition=false;
 int serial=0;
 void Invalidate(){++serial;busy=pending=transition=false;}
 bool Available() const {return !busy&&!pending&&!transition;}
 bool Claim(){if(!Available())return false;busy=true;return true;}
 bool Take(int token){if(token!=serial||!pending||busy)return false;pending=false;transition=true;return true;}
 void Finish(int token){if(token==serial)busy=false;}
 void Ack(int token){if(token==serial)transition=false;}
};
