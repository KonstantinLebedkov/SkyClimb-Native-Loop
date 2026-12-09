Scriptname SkyClimbIdleNative Hidden
Int Function ClaimToken() Global Native
Function Finish(Int token) Global Native
Int Function Take(Int token) Global Native
Int Function Claim() Global Native
Bool Function ValidateClaim(Int token) Global Native
Function Configure(ObjectReference vault, ObjectReference medium, ObjectReference high, ObjectReference indicator, Bool Jump, Bool vaulting, Bool ledges) Global Native
Function Suspend() Global Native
Function Options(Bool Jump, Bool vaulting, Bool ledges) Global Native
Function Ack(Int token) Global Native
