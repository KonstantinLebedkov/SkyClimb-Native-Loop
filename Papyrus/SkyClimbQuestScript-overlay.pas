.info
  .source "SkyClimbQuestScript.psc"
  .modifyTime 1794694641
  .compileTime 1794694643
  .user "lebed"
  .computer "KOSTJA-S_NOTE"
.endInfo
.userFlagsRef
  .flag hidden 0
  .flag conditional 1
.endUserFlagsRef
.objectTable
  .object SkyClimbQuestScript Quest
    .userFlags 0
    .docString ""
    .autoState 
    .variableTable
      .variable canParkour bool
        .userFlags 0
        .initialValue false
      .endVariable
      .variable couldParkourLastFrame bool
        .userFlags 0
        .initialValue false
      .endVariable
      .variable climbStarted bool
        .userFlags 0
        .initialValue false
      .endVariable
      .variable parkourType int
        .userFlags 0
        .initialValue -1
      .endVariable
      .variable lastParkourPosX float
        .userFlags 0
        .initialValue None
      .endVariable
      .variable lastParkourPosY float
        .userFlags 0
        .initialValue None
      .endVariable
      .variable lastParkourPosZ float
        .userFlags 0
        .initialValue None
      .endVariable
      .variable nlRecoveryPending bool
        .userFlags 0
        .initialValue false
      .endVariable
      .variable nlRecoveryGeneration int
        .userFlags 0
        .initialValue 0
      .endVariable
      .variable nlRecoveryOwner int
        .userFlags 0
        .initialValue 0
      .endVariable
      .variable nlRecoveryAttempts int
        .userFlags 0
        .initialValue 0
      .endVariable
      .variable nlRecoveryReason int
        .userFlags 0
        .initialValue 0
      .endVariable
      .variable ::highMarkerRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::medMarkerRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::vaultMarkerRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::highActivatorRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::medActivatorRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::vaultActivatorRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::highActivatorProp_var activator
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::medActivatorProp_var activator
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::vaultActivatorProp_var activator
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::highMarkerProp_var furniture
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::medMarkerProp_var furniture
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::vaultMarkerProp_var furniture
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::indicatorRef_var objectreference
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::indicatorObject_var miscobject
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::EnableLedges_var bool
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::EnableVaulting_var bool
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::UseJumpKey_var bool
        .userFlags 0
        .initialValue None
      .endVariable
      .variable ::ClimbKey_var int
        .userFlags 0
        .initialValue None
      .endVariable
    .endVariableTable
    .propertyTable
	  .property highMarkerRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::highMarkerRef_var
	  .endProperty
	  .property medMarkerRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::medMarkerRef_var
	  .endProperty
	  .property vaultMarkerRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::vaultMarkerRef_var
	  .endProperty
	  .property highActivatorRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::highActivatorRef_var
	  .endProperty
	  .property medActivatorRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::medActivatorRef_var
	  .endProperty
	  .property vaultActivatorRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::vaultActivatorRef_var
	  .endProperty
	  .property highActivatorProp Activator auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::highActivatorProp_var
	  .endProperty
	  .property medActivatorProp Activator auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::medActivatorProp_var
	  .endProperty
	  .property vaultActivatorProp Activator auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::vaultActivatorProp_var
	  .endProperty
	  .property highMarkerProp Furniture auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::highMarkerProp_var
	  .endProperty
	  .property medMarkerProp Furniture auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::medMarkerProp_var
	  .endProperty
	  .property vaultMarkerProp Furniture auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::vaultMarkerProp_var
	  .endProperty
	  .property indicatorRef ObjectReference auto
	    .userFlags 1
	    .docString ""
	    .autoVar ::indicatorRef_var
	  .endProperty
	  .property indicatorObject MiscObject auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::indicatorObject_var
	  .endProperty
	  .property EnableLedges Bool auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::EnableLedges_var
	  .endProperty
	  .property EnableVaulting Bool auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::EnableVaulting_var
	  .endProperty
	  .property UseJumpKey Bool auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::UseJumpKey_var
	  .endProperty
	  .property ClimbKey Int auto
	    .userFlags 0
	    .docString ""
	    .autoVar ::ClimbKey_var
	  .endProperty
    .endPropertyTable
    .stateTable
      .state
        .function GetState
          .userFlags 0
          .docString "Function that returns the current state"
          .return String
          .paramTable
          .endParamTable
          .localTable
          .endLocalTable
          .code
            RETURN ::state
          .endCode
        .endFunction
        .function GotoState
          .userFlags 0
          .docString "Function that switches this object to the specified state"
          .return None
          .paramTable
            .param newState String
          .endParamTable
          .localTable
            .local ::NoneVar None
          .endLocalTable
          .code
            CALLMETHOD onEndState self ::NoneVar
            ASSIGN ::state newState
            CALLMETHOD onBeginState self ::NoneVar
          .endCode
        .endFunction
        .function Maintenance 
          .userFlags 0
          .docString ""
          .return NONE
          .paramTable
          .endParamTable
          .localTable
            .local ::temp0 int
            .local ::temp1 bool
            .local ::nonevar none
          .endLocalTable
          .code
            IADD ::temp0 nlRecoveryGeneration 1 ;@line 20
            ASSIGN nlRecoveryGeneration ::temp0 ;@line 20
            COMPARELTE ::temp1 nlRecoveryGeneration 0 ;@line 21
            JUMPF ::temp1 label1 ;@line 21
            ASSIGN nlRecoveryGeneration 1 ;@line 22
            JUMP label0
            label1:
            label0:
            ASSIGN nlRecoveryOwner 0 ;@line 24
            ASSIGN nlRecoveryPending true ;@line 25
            ASSIGN nlRecoveryAttempts 0 ;@line 26
            ASSIGN nlRecoveryReason 0 ;@line 27
            CALLSTATIC skyclimbidlenative Suspend ::nonevar  ;@line 28
            CALLMETHOD UnregisterForUpdate self ::nonevar  ;@line 29
            ASSIGN lastParkourPosX 0.0 ;@line 30
            ASSIGN lastParkourPosY 0.0 ;@line 31
            ASSIGN lastParkourPosZ 0.0 ;@line 32
            ASSIGN couldParkourLastFrame false ;@line 33
            ASSIGN canParkour false ;@line 34
            ASSIGN climbStarted false ;@line 35
            ASSIGN parkourType -1 ;@line 36
            CALLMETHOD UnregisterForAllKeys self ::nonevar  ;@line 37
            JUMPF ::UseJumpKey_var label3 ;@line 38
            CALLSTATIC input GetMappedKey ::temp0 "Jump" 255 ;@line 39
            CALLMETHOD RegisterForKey self ::nonevar ::temp0 ;@line 39
            JUMP label2
            label3:
            CALLMETHOD RegisterForKey self ::nonevar ::ClimbKey_var ;@line 41
            label2:
            CALLMETHOD RegisterForModEvent self ::nonevar "SkyClimbNativeTransition" "OnNativeTransition" ;@line 43
            CALLMETHOD RegisterForMenu self ::nonevar "Journal Menu" ;@line 44
            CALLMETHOD RegisterForModEvent self ::nonevar "SkyClimbNativeRecover" "OnNativeRecover" ;@line 45
            CALLSTATIC debug Trace ::nonevar "[SkyClimb NL] Recovery requested (package 2.0.2)." 0 ;@line 46
            CALLMETHOD RegisterForSingleUpdate self ::nonevar 0.5 ;@line 47
          .endCode
        .endFunction
        .function OnUpdate 
          .userFlags 0
          .docString ""
          .return NONE
          .paramTable
          .endParamTable
          .localTable
            .local ::temp2 bool
            .local ticket Int
            .local complete Bool
            .local ::nonevar none
            .local ::temp3 bool
            .local ::temp4 string
          .endLocalTable
          .code
            NOT ::temp2 nlRecoveryPending ;@line 51
            JUMPF ::temp2 label5 ;@line 51
            RETURN none ;@line 52
            JUMP label4
            label5:
            label4:
            ASSIGN ticket nlRecoveryGeneration ;@line 54
            COMPAREEQ ::temp2 nlRecoveryOwner ticket ;@line 55
            JUMPF ::temp2 label7 ;@line 55
            RETURN none ;@line 56
            JUMP label6
            label7:
            label6:
            ASSIGN nlRecoveryOwner ticket ;@line 58
            CALLMETHOD NLAttempt self ::temp2 ticket ;@line 59
            ASSIGN complete ::temp2 ;@line 59
            CALLMETHOD NLCurrent self ::temp2 ticket ;@line 60
            NOT ::temp2 ::temp2 ;@line 60
            JUMPF ::temp2 label9 ;@line 60
            RETURN none ;@line 61
            JUMP label8
            label9:
            label8:
            JUMPF complete label16 ;@line 63
            CALLMETHOD UnregisterForUpdate self ::nonevar  ;@line 64
            CALLMETHOD NLCurrent self ::temp2 ticket ;@line 65
            NOT ::temp2 ::temp2 ;@line 65
            JUMPF ::temp2 label12 ;@line 65
            RETURN none ;@line 66
            JUMP label11
            label12:
            label11:
            ASSIGN nlRecoveryPending false ;@line 68
            ASSIGN nlRecoveryOwner 0 ;@line 69
            CALLSTATIC skyclimbidlenative Configure ::nonevar ::vaultMarkerRef_var ::medMarkerRef_var ::highMarkerRef_var ::indicatorRef_var ::UseJumpKey_var ::EnableVaulting_var ::EnableLedges_var ;@line 70
            COMPAREEQ ::temp2 nlRecoveryGeneration ticket ;@line 71
            CAST ::temp2 ::temp2 ;@line 71
            JUMPF ::temp2 label14 ;@line 71
            NOT ::temp3 nlRecoveryPending ;@line 71
            CAST ::temp2 ::temp3 ;@line 71
            label14:
            JUMPF ::temp2 label15 ;@line 71
            CAST ::temp4 nlRecoveryAttempts ;@line 72
            STRCAT ::temp4 "[SkyClimb NL] Recovery complete; creation passes=" ::temp4 ;@line 72
            CALLSTATIC debug Trace ::nonevar ::temp4 0 ;@line 72
            JUMP label13
            label15:
            label13:
            JUMP label10
            label16:
            ASSIGN nlRecoveryOwner 0 ;@line 75
            CALLMETHOD RegisterForSingleUpdate self ::nonevar 0.5 ;@line 76
            label10:
          .endCode
        .endFunction
        .function NLCurrent 
          .userFlags 0
          .docString ""
          .return Bool
          .paramTable
            .param ticket Int
          .endParamTable
          .localTable
            .local ::temp5 bool
            .local ::temp6 bool
          .endLocalTable
          .code
            CAST ::temp5 nlRecoveryPending ;@line 81
            JUMPF ::temp5 label17 ;@line 81
            COMPAREEQ ::temp5 nlRecoveryGeneration ticket ;@line 81
            CAST ::temp5 ::temp5 ;@line 81
            label17:
            CAST ::temp5 ::temp5 ;@line 81
            JUMPF ::temp5 label18 ;@line 81
            COMPAREEQ ::temp6 nlRecoveryOwner ticket ;@line 81
            CAST ::temp5 ::temp6 ;@line 81
            label18:
            RETURN ::temp5 ;@line 81
          .endCode
        .endFunction
        .function NLValid 
          .userFlags 0
          .docString ""
          .return Bool
          .paramTable
            .param reference ObjectReference
          .endParamTable
          .localTable
            .local ::temp7 objectreference
            .local ::temp8 bool
          .endLocalTable
          .code
            CAST ::temp7 None ;@line 85
            COMPAREEQ ::temp8 reference ::temp7 ;@line 85
            JUMPF ::temp8 label20 ;@line 85
            RETURN false ;@line 86
            JUMP label19
            label20:
            label19:
            CALLMETHOD IsDeleted reference ::temp8  ;@line 88
            NOT ::temp8 ::temp8 ;@line 88
            RETURN ::temp8 ;@line 88
          .endCode
        .endFunction
        .function NLMask 
          .userFlags 0
          .docString ""
          .return Int
          .paramTable
          .endParamTable
          .localTable
            .local ::temp9 bool
            .local mask Int
            .local ::temp10 int
          .endLocalTable
          .code
            ASSIGN mask 0 ;@line 92
            CALLMETHOD NLValid self ::temp9 ::vaultActivatorRef_var ;@line 93
            JUMPF ::temp9 label22 ;@line 93
            IADD ::temp10 mask 1 ;@line 94
            ASSIGN mask ::temp10 ;@line 94
            JUMP label21
            label22:
            label21:
            CALLMETHOD NLValid self ::temp9 ::vaultMarkerRef_var ;@line 96
            JUMPF ::temp9 label24 ;@line 96
            IADD ::temp10 mask 2 ;@line 97
            ASSIGN mask ::temp10 ;@line 97
            JUMP label23
            label24:
            label23:
            CALLMETHOD NLValid self ::temp9 ::medActivatorRef_var ;@line 99
            JUMPF ::temp9 label26 ;@line 99
            IADD ::temp10 mask 4 ;@line 100
            ASSIGN mask ::temp10 ;@line 100
            JUMP label25
            label26:
            label25:
            CALLMETHOD NLValid self ::temp9 ::medMarkerRef_var ;@line 102
            JUMPF ::temp9 label28 ;@line 102
            IADD ::temp10 mask 8 ;@line 103
            ASSIGN mask ::temp10 ;@line 103
            JUMP label27
            label28:
            label27:
            CALLMETHOD NLValid self ::temp9 ::highActivatorRef_var ;@line 105
            JUMPF ::temp9 label30 ;@line 105
            IADD ::temp10 mask 16 ;@line 106
            ASSIGN mask ::temp10 ;@line 106
            JUMP label29
            label30:
            label29:
            CALLMETHOD NLValid self ::temp9 ::highMarkerRef_var ;@line 108
            JUMPF ::temp9 label32 ;@line 108
            IADD ::temp10 mask 32 ;@line 109
            ASSIGN mask ::temp10 ;@line 109
            JUMP label31
            label32:
            label31:
            CALLMETHOD NLValid self ::temp9 ::indicatorRef_var ;@line 111
            JUMPF ::temp9 label34 ;@line 111
            IADD ::temp10 mask 64 ;@line 112
            ASSIGN mask ::temp10 ;@line 112
            JUMP label33
            label34:
            label33:
            RETURN mask ;@line 114
          .endCode
        .endFunction
        .function NLWait 
          .userFlags 0
          .docString ""
          .return NONE
          .paramTable
            .param reason Int
            .param detail String
          .endParamTable
          .localTable
            .local ::temp11 bool
            .local ::temp12 string
            .local ::nonevar none
          .endLocalTable
          .code
            COMPAREEQ ::temp11 nlRecoveryReason reason ;@line 118
            NOT ::temp11 ::temp11 ;@line 118
            JUMPF ::temp11 label36 ;@line 118
            ASSIGN nlRecoveryReason reason ;@line 119
            STRCAT ::temp12 "[SkyClimb NL] Recovery waiting: " detail ;@line 120
            CALLSTATIC debug Trace ::nonevar ::temp12 0 ;@line 120
            JUMP label35
            label36:
            label35:
          .endCode
        .endFunction
        .function NLResolve 
          .userFlags 0
          .docString ""
          .return ObjectReference
          .paramTable
            .param existing ObjectReference
            .param baseObject Form
            .param player Actor
            .param ticket Int
          .endParamTable
          .localTable
            .local ::temp13 bool
            .local ::temp14 form
            .local ::temp15 bool
            .local ::temp16 objectreference
            .local created ObjectReference
            .local ::nonevar none
          .endLocalTable
          .code
            CALLMETHOD NLValid self ::temp13 existing ;@line 125
            JUMPF ::temp13 label38 ;@line 125
            RETURN existing ;@line 126
            JUMP label37
            label38:
            label37:
            CALLMETHOD NLCurrent self ::temp13 ticket ;@line 128
            NOT ::temp13 ::temp13 ;@line 128
            CAST ::temp13 ::temp13 ;@line 128
            JUMPT ::temp13 label40 ;@line 128
            CAST ::temp14 None ;@line 128
            COMPAREEQ ::temp15 baseObject ::temp14 ;@line 128
            CAST ::temp13 ::temp15 ;@line 128
            label40:
            JUMPF ::temp13 label41 ;@line 128
            CAST ::temp16 None ;@line 129
            RETURN ::temp16 ;@line 129
            JUMP label39
            label41:
            label39:
            CALLMETHOD PlaceAtMe player ::temp16 baseObject 1 true false ;@line 131
            ASSIGN created ::temp16 ;@line 131
            CALLMETHOD NLCurrent self ::temp15 ticket ;@line 132
            NOT ::temp13 ::temp15 ;@line 132
            JUMPF ::temp13 label45 ;@line 132
            CAST ::temp16 None ;@line 134
            COMPAREEQ ::temp15 created ::temp16 ;@line 134
            NOT ::temp15 ::temp15 ;@line 134
            JUMPF ::temp15 label44 ;@line 134
            CALLMETHOD DisableNoWait created ::nonevar false ;@line 135
            CALLMETHOD Delete created ::nonevar  ;@line 136
            JUMP label43
            label44:
            label43:
            CAST ::temp16 None ;@line 138
            RETURN ::temp16 ;@line 138
            JUMP label42
            label45:
            label42:
            RETURN created ;@line 140
          .endCode
        .endFunction
        .function NLAttempt 
          .userFlags 0
          .docString ""
          .return Bool
          .paramTable
            .param ticket Int
          .endParamTable
          .localTable
            .local ::temp17 bool
            .local ::temp18 actor
            .local ::temp19 cell
            .local ::temp20 cell
            .local ::temp21 int
            .local ::temp22 form
            .local ::temp23 objectreference
            .local ::temp25 bool
            .local player Actor
            .local ::nonevar none
            .local resolved ObjectReference
            .local mask Int
            .local ::temp24 string
          .endLocalTable
          .code
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 144
            NOT ::temp17 ::temp17 ;@line 144
            JUMPF ::temp17 label47 ;@line 144
            RETURN false ;@line 145
            JUMP label46
            label47:
            label46:
            CALLSTATIC game GetPlayer ::temp18  ;@line 147
            ASSIGN player ::temp18 ;@line 147
            CAST ::temp18 None ;@line 148
            COMPAREEQ ::temp17 player ::temp18 ;@line 148
            JUMPF ::temp17 label49 ;@line 148
            CALLMETHOD NLWait self ::nonevar 1 "player unavailable" ;@line 149
            RETURN false ;@line 150
            JUMP label48
            label49:
            label48:
            CALLMETHOD GetParentCell player ::temp19  ;@line 152
            CAST ::temp20 None ;@line 152
            COMPAREEQ ::temp17 ::temp19 ::temp20 ;@line 152
            JUMPF ::temp17 label51 ;@line 152
            CALLMETHOD NLWait self ::nonevar 2 "player cell unavailable" ;@line 153
            RETURN false ;@line 154
            JUMP label50
            label51:
            label50:
            CALLMETHOD Is3DLoaded player ::temp17  ;@line 156
            NOT ::temp17 ::temp17 ;@line 156
            JUMPF ::temp17 label53 ;@line 156
            CALLMETHOD NLWait self ::nonevar 3 "player 3D unavailable" ;@line 157
            RETURN false ;@line 158
            JUMP label52
            label53:
            label52:
            CALLSTATIC utility IsInMenuMode ::temp17  ;@line 160
            JUMPF ::temp17 label55 ;@line 160
            CALLMETHOD NLWait self ::nonevar 4 "menu mode" ;@line 161
            RETURN false ;@line 162
            JUMP label54
            label55:
            label54:
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 164
            NOT ::temp17 ::temp17 ;@line 164
            JUMPF ::temp17 label57 ;@line 164
            RETURN false ;@line 165
            JUMP label56
            label57:
            label56:
            IADD ::temp21 nlRecoveryAttempts 1 ;@line 167
            ASSIGN nlRecoveryAttempts ::temp21 ;@line 167
            CAST ::temp22 ::vaultActivatorProp_var ;@line 168
            CALLMETHOD NLResolve self ::temp23 ::vaultActivatorRef_var ::temp22 player ticket ;@line 168
            ASSIGN resolved ::temp23 ;@line 168
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 169
            NOT ::temp17 ::temp17 ;@line 169
            JUMPF ::temp17 label59 ;@line 169
            RETURN false ;@line 170
            JUMP label58
            label59:
            label58:
            ASSIGN ::vaultActivatorRef_var resolved ;@line 172
            CAST ::temp22 ::vaultMarkerProp_var ;@line 173
            CALLMETHOD NLResolve self ::temp23 ::vaultMarkerRef_var ::temp22 player ticket ;@line 173
            ASSIGN resolved ::temp23 ;@line 173
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 174
            NOT ::temp17 ::temp17 ;@line 174
            JUMPF ::temp17 label61 ;@line 174
            RETURN false ;@line 175
            JUMP label60
            label61:
            label60:
            ASSIGN ::vaultMarkerRef_var resolved ;@line 177
            CAST ::temp22 ::medActivatorProp_var ;@line 178
            CALLMETHOD NLResolve self ::temp23 ::medActivatorRef_var ::temp22 player ticket ;@line 178
            ASSIGN resolved ::temp23 ;@line 178
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 179
            NOT ::temp17 ::temp17 ;@line 179
            JUMPF ::temp17 label63 ;@line 179
            RETURN false ;@line 180
            JUMP label62
            label63:
            label62:
            ASSIGN ::medActivatorRef_var resolved ;@line 182
            CAST ::temp22 ::medMarkerProp_var ;@line 183
            CALLMETHOD NLResolve self ::temp23 ::medMarkerRef_var ::temp22 player ticket ;@line 183
            ASSIGN resolved ::temp23 ;@line 183
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 184
            NOT ::temp17 ::temp17 ;@line 184
            JUMPF ::temp17 label65 ;@line 184
            RETURN false ;@line 185
            JUMP label64
            label65:
            label64:
            ASSIGN ::medMarkerRef_var resolved ;@line 187
            CAST ::temp22 ::highActivatorProp_var ;@line 188
            CALLMETHOD NLResolve self ::temp23 ::highActivatorRef_var ::temp22 player ticket ;@line 188
            ASSIGN resolved ::temp23 ;@line 188
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 189
            NOT ::temp17 ::temp17 ;@line 189
            JUMPF ::temp17 label67 ;@line 189
            RETURN false ;@line 190
            JUMP label66
            label67:
            label66:
            ASSIGN ::highActivatorRef_var resolved ;@line 192
            CAST ::temp22 ::highMarkerProp_var ;@line 193
            CALLMETHOD NLResolve self ::temp23 ::highMarkerRef_var ::temp22 player ticket ;@line 193
            ASSIGN resolved ::temp23 ;@line 193
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 194
            NOT ::temp17 ::temp17 ;@line 194
            JUMPF ::temp17 label69 ;@line 194
            RETURN false ;@line 195
            JUMP label68
            label69:
            label68:
            ASSIGN ::highMarkerRef_var resolved ;@line 197
            CAST ::temp22 ::indicatorObject_var ;@line 198
            CALLMETHOD NLResolve self ::temp23 ::indicatorRef_var ::temp22 player ticket ;@line 198
            ASSIGN resolved ::temp23 ;@line 198
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 199
            NOT ::temp17 ::temp17 ;@line 199
            JUMPF ::temp17 label71 ;@line 199
            RETURN false ;@line 200
            JUMP label70
            label71:
            label70:
            ASSIGN ::indicatorRef_var resolved ;@line 202
            CALLMETHOD NLMask self ::temp21  ;@line 203
            ASSIGN mask ::temp21 ;@line 203
            COMPAREEQ ::temp17 mask 127 ;@line 204
            NOT ::temp17 ::temp17 ;@line 204
            JUMPF ::temp17 label73 ;@line 204
            CAST ::temp24 mask ;@line 205
            STRCAT ::temp24 "incomplete objects; valid-mask=" ::temp24 ;@line 205
            CALLMETHOD NLWait self ::nonevar 5 ::temp24 ;@line 205
            RETURN false ;@line 206
            JUMP label72
            label73:
            label72:
            CALLSTATIC po3_sksefunctions SetLinkedRef ::nonevar ::vaultActivatorRef_var ::vaultMarkerRef_var None ;@line 208
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 209
            NOT ::temp17 ::temp17 ;@line 209
            JUMPF ::temp17 label75 ;@line 209
            RETURN false ;@line 210
            JUMP label74
            label75:
            label74:
            CALLSTATIC po3_sksefunctions SetLinkedRef ::nonevar ::medActivatorRef_var ::medMarkerRef_var None ;@line 212
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 213
            NOT ::temp17 ::temp17 ;@line 213
            JUMPF ::temp17 label77 ;@line 213
            RETURN false ;@line 214
            JUMP label76
            label77:
            label76:
            CALLSTATIC po3_sksefunctions SetLinkedRef ::nonevar ::highActivatorRef_var ::highMarkerRef_var None ;@line 216
            CALLMETHOD NLCurrent self ::temp17 ticket ;@line 217
            NOT ::temp17 ::temp17 ;@line 217
            JUMPF ::temp17 label79 ;@line 217
            RETURN false ;@line 218
            JUMP label78
            label79:
            label78:
            CALLMETHOD GetLinkedRef ::vaultActivatorRef_var ::temp23 NONE ;@line 220
            COMPAREEQ ::temp17 ::temp23 ::vaultMarkerRef_var ;@line 220
            NOT ::temp17 ::temp17 ;@line 220
            CAST ::temp17 ::temp17 ;@line 220
            JUMPT ::temp17 label81 ;@line 220
            CALLMETHOD GetLinkedRef ::medActivatorRef_var ::temp23 NONE ;@line 220
            COMPAREEQ ::temp25 ::temp23 ::medMarkerRef_var ;@line 220
            NOT ::temp25 ::temp25 ;@line 220
            CAST ::temp17 ::temp25 ;@line 220
            label81:
            CAST ::temp17 ::temp17 ;@line 220
            JUMPT ::temp17 label82 ;@line 220
            CALLMETHOD GetLinkedRef ::highActivatorRef_var ::temp23 NONE ;@line 220
            COMPAREEQ ::temp25 ::temp23 ::highMarkerRef_var ;@line 220
            NOT ::temp25 ::temp25 ;@line 220
            CAST ::temp17 ::temp25 ;@line 220
            label82:
            JUMPF ::temp17 label83 ;@line 220
            CALLMETHOD NLWait self ::nonevar 6 "linked references incomplete" ;@line 221
            RETURN false ;@line 222
            JUMP label80
            label83:
            label80:
            CALLMETHOD NLCurrent self ::temp25 ticket ;@line 224
            NOT ::temp17 ::temp25 ;@line 224
            JUMPF ::temp17 label85 ;@line 224
            RETURN false ;@line 225
            JUMP label84
            label85:
            label84:
            CALLMETHOD DisableNoWait ::indicatorRef_var ::nonevar false ;@line 228
            CALLMETHOD NLCurrent self ::temp25 ticket ;@line 229
            NOT ::temp17 ::temp25 ;@line 229
            JUMPF ::temp17 label87 ;@line 229
            RETURN false ;@line 230
            JUMP label86
            label87:
            label86:
            CALLMETHOD IsDisabled ::indicatorRef_var ::temp25  ;@line 232
            NOT ::temp17 ::temp25 ;@line 232
            JUMPF ::temp17 label89 ;@line 232
            CALLMETHOD NLWait self ::nonevar 7 "indicator disable pending" ;@line 233
            RETURN false ;@line 234
            JUMP label88
            label89:
            label88:
            CALLMETHOD NLMask self ::temp21  ;@line 236
            COMPAREEQ ::temp25 ::temp21 127 ;@line 236
            RETURN ::temp25 ;@line 236
          .endCode
        .endFunction
      .endState
    .endStateTable
  .endObject
.endObjectTable