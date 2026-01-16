local truegear = require "truegear"

local hookIds = {}
local resetHook = true
local resetAirStrikeHook = true

local canRopeClimb = false
local isLastLeftClimb = false
local playerName = nil
local playerID = 0

local shootTime = 0
local isLeftHandRopeClimb = false
local isRightHandRopeClimb = false
local lastMagTime = 0



local function deepCopy(original)
    local copy = {}
    for k, v in pairs(original) do
        if type(v) == "table" then
            copy[k] = deepCopy(v) 
        else
            copy[k] = v
        end
    end
    return copy
end

function SendMessage(context)
	if context then
		print(context .. "\n")
		return
	end
	print("nil\n")
end

function ExtractPlayerId(fullName)
    local id = fullName:match("_(%d+)$")
    if id then
        return tonumber(id)
    end
    return fullName:match("_(%d+)$") or ""
end

function PlayAngle(event,tmpAngle,tmpVertical)

	local oriObject = truegear.find_effect(event)
    local rootObject = deepCopy(oriObject)

	local angle = (tmpAngle - 22.5 > 0) and (tmpAngle - 22.5) or (360 - tmpAngle)
	
    local horCount = math.floor(angle / 45) + 1
	local verCount = (tmpVertical > 0.1) and -4 or (tmpVertical < 0 and 8 or 0)


	for kk, track in pairs(rootObject.tracks) do
        if tostring(track.action_type) == "Shake" then
            for i = 1, #track.index do
                if verCount ~= 0 then
                    track.index[i] = track.index[i] + verCount
                end
                if horCount < 8 then
                    if track.index[i] < 50 then
                        local remainder = track.index[i] % 4
                        if horCount <= remainder then
                            track.index[i] = track.index[i] - horCount
                        elseif horCount <= (remainder + 4) then
                            local num1 = horCount - remainder
                            track.index[i] = track.index[i] - remainder + 99 + num1
                        else
                            track.index[i] = track.index[i] + 2
                        end
                    else
                        local remainder = 3 - (track.index[i] % 4)
                        if horCount <= remainder then
                            track.index[i] = track.index[i] + horCount
                        elseif horCount <= (remainder + 4) then
                            local num1 = horCount - remainder
                            track.index[i] = track.index[i] + remainder - 99 - num1
                        else
                            track.index[i] = track.index[i] - 2
                        end
                    end
                end
            end
            if track.index then
                local filteredIndex = {}
                for _, v in pairs(track.index) do
                    if not (v < 0 or (v > 19 and v < 100) or v > 119) then
                        table.insert(filteredIndex, v)
                    end
                end
                track.index = filteredIndex
            end
        elseif tostring(track.action_type) ==  "Electrical" then
            for i = 1, #track.index do
                if horCount <= 4 then
                    track.index[i] = 0
                else
                    track.index[i] = 100
                end
            end
            if horCount == 1 or horCount == 8 or horCount == 4 or horCount == 5 then
                track.index = {0, 100}
            end
        end
    end

	truegear.play_effect_by_content(rootObject)
end


function RegisterAirStrike()
	RegisterHook("/Game/_ZC15_/Blueprints/Weapons/Pistols/Weapon_AirstrikeGun.Weapon_AirstrikeGun_C:FireGunServer", FireGunServer)
	RegisterHook("/Game/_ZC15_/Blueprints/Weapons/Pistols/Weapon_AirstrikeGun.Weapon_AirstrikeGun_C:EndFireGunServer", EndFireGunServer)
	RegisterHook("/Game/_ZC15_/Blueprints/Weapons/Pistols/Weapon_AirstrikeGun.Weapon_AirstrikeGun_C:HandleCooldown", HandleCooldown)
	RegisterHook("/Game/_ZC15_/Blueprints/Weapons/Pistols/Weapon_AirstrikeGun.Weapon_AirstrikeGun_C:FireBullet", FireBullet)
	RegisterHook("/Game/_ZC15_/Blueprints/Weapons/Pistols/Weapon_AirstrikeGun.Weapon_AirstrikeGun_C:AttachmentAttach", AttachmentAttach)
end

function RegisterHooks()


	for k,v in pairs(hookIds) do
		UnregisterHook(k, v.id1, v.id2)
	end
		
	hookIds = {}



	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:OnGrabItem"
	local hook1, hook2 = RegisterHook(funcName, OnGrabItem)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Weapons/WeaponBase.WeaponBase_C:FireProjectileLocal"
	local hook1, hook2 = RegisterHook(funcName, FireProjectileLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:HandleDamageLocal"
	local hook1, hook2 = RegisterHook(funcName, HandleDamageLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:DieLocal"
	local hook1, hook2 = RegisterHook(funcName, DieLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Weapons/Magazines/MagazineBase.MagazineBase_C:RemoveAmmo"
	local hook1, hook2 = RegisterHook(funcName, RemoveAmmo)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:UpdateHeartbeatSFX"
	local hook1, hook2 = RegisterHook(funcName, UpdateHeartbeatSFX)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:K2_OnStartCrouch"
	local hook1, hook2 = RegisterHook(funcName, K2_OnStartCrouch)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:K2_OnEndCrouch"
	local hook1, hook2 = RegisterHook(funcName, K2_OnEndCrouch)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:OnJumped"
	local hook1, hook2 = RegisterHook(funcName, OnJumped)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/GrippableStaticMeshActorBase.GrippableStaticMeshActorBase_C:MeleeImpactParticlesLocal"
	local hook1, hook2 = RegisterHook(funcName, MeleeImpactParticlesLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Weapons/WeaponBase.WeaponBase_C:ChamberAmmo"
	local hook1, hook2 = RegisterHook(funcName, ChamberAmmo)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/WeaponBase.WeaponBase_C:AttachmentAttach"
	local hook1, hook2 = RegisterHook(funcName, AttachmentAttach)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/WeaponBase.WeaponBase_C:AttachmentRelease"
	local hook1, hook2 = RegisterHook(funcName, AttachmentRelease)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:ClimbingStarted_LocalPlayer"
	local hook1, hook2 = RegisterHook(funcName, ClimbingStarted_LocalPlayer)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:ClimbingEnded_LocalPlayer"
	local hook1, hook2 = RegisterHook(funcName, ClimbingEnded_LocalPlayer)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:ExplosionHaptics"
	local hook1, hook2 = RegisterHook(funcName, ExplosionHaptics)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetGrenadeSlot3AttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetGrenadeSlot3AttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetGrenadeSlot2AttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetGrenadeSlot2AttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetGrenadeSlotAttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetGrenadeSlotAttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetTertiarySlotAttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetTertiarySlotAttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetSecondarySlotAttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetSecondarySlotAttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetPrimarySlotAttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetPrimarySlotAttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:SetMeleeSlotAttachedLocal"
	local hook1, hook2 = RegisterHook(funcName, SetMeleeSlotAttachedLocal)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/Grenades/GrenadeBase.GrenadeBase_C:AutoReleasePin"
	local hook1, hook2 = RegisterHook(funcName, AutoReleasePin)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/GrippableStaticMeshActorBase.GrippableStaticMeshActorBase_C:PlayImpactSound"
	local hook1, hook2 = RegisterHook(funcName, PlayImpactSound)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Activatables/ActivatableRopeClimber.ActivatableRopeClimber_C:StartRopeClimber"
	local hook1, hook2 = RegisterHook(funcName, StartRopeClimber)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Activatables/ActivatableRopeClimber.ActivatableRopeClimber_C:CancelRopeClimber"
	local hook1, hook2 = RegisterHook(funcName, CancelRopeClimber)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Activatables/ActivatableRopeClimber.ActivatableRopeClimber_C:OnRep_RopeClimberState"
	local hook1, hook2 = RegisterHook(funcName, OnRep_RopeClimberState)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/Magazines/MagazineBase.MagazineBase_C:SetOutOfPoolState_local"
	local hook1, hook2 = RegisterHook(funcName, SetOutOfPoolState_local)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Script/Engine.PlayerController:PlayHapticEffect"
	local hook1, hook2 = RegisterHook(funcName, PlayHapticEffect)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Weapons/Attachments/Attachment_GrenadeLauncherBase.Attachment_GrenadeLauncherBase_C:Recoil"
	local hook1, hook2 = RegisterHook(funcName, Recoil)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Weapons/Ammos/AmmoBoxBase.AmmoBoxBase_C:RemoveAmmo"
	local hook1, hook2 = RegisterHook(funcName, AmmoBoxRemoveAmmo)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

    local funcName = "/Game/Vendetta/Blueprints/Weapons/Heavy/WeaponRocketLauncherBase.WeaponRocketLauncherBase_C:AttachmentAttach"
	local hook1, hook2 = RegisterHook(funcName, AttachmentAttach)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }	
	
    local funcName = "/Game/Vendetta/Blueprints/Weapons/Shotguns/WeaponShotgunBase.WeaponShotgunBase_C:LerpPumpMeshTimeline__FinishedFunc"
	local hook1, hook2 = RegisterHook(funcName, LerpPumpMeshTimeline__FinishedFunc)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:AddBlindness"
	local hook1, hook2 = RegisterHook(funcName, AddBlindness)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Vehicles/VehicleBase.VehicleBase_C:SitPlayerInVehicle"
	local hook1, hook2 = RegisterHook(funcName, SitPlayerInVehicle)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Player/PlayerPawnCharacter.PlayerPawnCharacter_C:OnReviveShotUsed"
	local hook1, hook2 = RegisterHook(funcName, OnReviveShotUsed)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

    local funcName = "/Game/Vendetta/Blueprints/Weapons/AttachableStaticMeshActorBase.AttachableStaticMeshActorBase_C:MeleeDamage"
	local hook1, hook2 = RegisterHook(funcName, MeleeDamage)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

    local funcName = "/Game/Vendetta/Blueprints/Weapons/Attachments/Attachment_GrenadeLauncherBase.Attachment_GrenadeLauncherBase_C:SetAmmoChambered"
	local hook1, hook2 = RegisterHook(funcName, SetAmmoChambered)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Weapons/Shotguns/WeaponShotgunBase.WeaponShotgunBase_C:AttachmentAttach"
	local hook1, hook2 = RegisterHook(funcName, AttachmentAttach)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }	

    local funcName = "/Game/Vendetta/Blueprints/Components/VRLeverCustom.VRLeverCustom_C:OnGrip"
	local hook1, hook2 = RegisterHook(funcName, VRLeverCustom_COnGrip)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Components/VRLeverCustom.VRLeverCustom_C:OnGripRelease"
	local hook1, hook2 = RegisterHook(funcName, VRLeverCustom_COnGripRelease)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/Heavy/Weapon_MGL.Weapon_MGL_C:MagAngleTimeline__UpdateFunc"
	local hook1, hook2 = RegisterHook(funcName, MagAngleTimeline__UpdateFunc)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Vendetta/Blueprints/Weapons/Heavy/Weapon_MGL.Weapon_MGL_C:AttachmentAttach"
	local hook1, hook2 = RegisterHook(funcName, AttachmentAttach)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }	
	
    local funcName = "/Game/Vendetta/Blueprints/Weapons/Artillery/ArtilleryBase.ArtilleryBase_C:BndEvt__Artillery_VRButton_K2Node_ComponentBoundEvent_6_VRButtonStateChangedSignature__DelegateSignature"
	local hook1, hook2 = RegisterHook(funcName, BndEvt__Artillery_VRButton_K2Node_ComponentBoundEvent_6_VRButtonStateChangedSignature__DelegateSignature)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
    local funcName = "/Game/Vendetta/Blueprints/Activatables/ActivatableRopeClimber.ActivatableRopeClimber_C:BndEvt__ActivatableRopeClimber_EndVRButton_K2Node_ComponentBoundEvent_2_VRButtonStateChangedSignature__DelegateSignature"
	local hook1, hook2 = RegisterHook(funcName, BndEvt__ActivatableRopeClimber_EndVRButton_K2Node_ComponentBoundEvent_2_VRButtonStateChangedSignature__DelegateSignature)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

    local funcName = "/Game/Vendetta/Blueprints/Activatables/ActivatableButtonBase.ActivatableButtonBase_C:BndEvt__VRButton_K2Node_ComponentBoundEvent_0_VRButtonStateChangedSignature__DelegateSignature"
	local hook1, hook2 = RegisterHook(funcName, BndEvt__VRButton_K2Node_ComponentBoundEvent_0_VRButtonStateChangedSignature__DelegateSignature)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

end


-- *******************************************************************

local lastMGLTime = 0
function MagAngleTimeline__UpdateFunc(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	if os.clock() - lastMGLTime < 0.2 then
		lastMGLTime = os.clock()
		return
	end
	lastMGLTime = os.clock()
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandRotateBarrel")
		truegear.play_effect_by_uuid("LeftHandWeaponAttachmentRelease")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandRotateBarrel")
		truegear.play_effect_by_uuid("RightHandWeaponAttachmentRelease")
	end
	
end

local isLeftHandLever = false
local isRightHandLever = false

function VRLeverCustom_COnGripRelease(self,GrippingController,GripInformation)
	if not GrippingController:get():IsValid() then
		return
	end
	if not string.find(GrippingController:get():GetFullName(),playerID) then
		return
	end
	if GrippingController:get().MotionSource:ToString() == "Left" then
		SendMessage("StopLeftHandLever")	
		isLeftHandLever = false
	elseif GrippingController:get().MotionSource:ToString() == "Right" then
		SendMessage("StopRightHandLever")
		isRightHandLever = false
	end	
	
end


function VRLeverCustom_COnGrip(self,GrippingController,GripInformation)
	if not GrippingController:get():IsValid() then
		return
	end
	if not string.find(GrippingController:get():GetFullName(),playerID) then
		return
	end
	if GrippingController:get().MotionSource:ToString() == "Left" then
		SendMessage("StartLeftHandLever")	
		isLeftHandLever = true
	elseif GrippingController:get().MotionSource:ToString() == "Right" then
		SendMessage("StartRightHandLever")
		isRightHandLever = true
	end	
	
end

function BndEvt__Artillery_VRButton_K2Node_ComponentBoundEvent_6_VRButtonStateChangedSignature__DelegateSignature(self,ButtonState,InteractingActor,InteractingComponent)
	if not InteractingActor:get():IsValid() then
		return
	end
	if InteractingActor:get():GetFullName() ~= playerName then
		return
	end
	if string.find(InteractingComponent:get():GetFullName(),"Left") then
		SendMessage("LeftHandPressButton")	
		truegear.play_effect_by_uuid("LeftHandPressButton")
	elseif string.find(InteractingComponent:get():GetFullName(),"Right") then
		SendMessage("RightHandPressButton")	
		truegear.play_effect_by_uuid("RightHandPressButton")
	end		
end



function FireBullet(self)
	SendMessage("--------------------------------")
	SendMessage("FireBullet")		
end
local isLeftHandLaserShoot = false
local isRightHandLaserShoot = false

function HandleCooldown(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("HandleCooldown")		
	isLeftHandLaserShoot = false
	isRightHandLaserShoot = false
    SendMessage(self:get():GetFullName())
end

function FireGunServer(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	if self:get().CurrentCooldownTime > 0.5 and self:get().CurrentCooldownTime < 29.5 then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("FireGunServer")	
	SendMessage(tostring(self:get().CurrentCooldownTime))
	if self:get().GripControllerSecondary:IsValid() then
		SendMessage("Left")	
		SendMessage("Right")	
		isLeftHandLaserShoot = true
		isRightHandLaserShoot = true
		return
	end
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("Left")	
		isLeftHandLaserShoot = true
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("Right")
		isRightHandLaserShoot = true
	end	
    SendMessage(self:get():GetFullName())
end

function EndFireGunServer(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("EndFireGunServer")		
	isLeftHandLaserShoot = false
	isRightHandLaserShoot = false
    SendMessage(self:get():GetFullName())
end

function SetAmmoChambered(self)
	if not self:get().AttachedToWeapon:IsValid() then
		return
	end
	if not self:get().AttachedToWeapon.Owner:IsValid() then
		return
	end
	if self:get().AttachedToWeapon.Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().AttachedToWeapon.GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("SetAmmoChambered")		
    SendMessage(self:get():GetFullName())
    SendMessage(self:get().AttachedToWeapon:GetFullName())
	if self:get().AttachedToWeapon.GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandWeaponAttachmentAttach")
		truegear.play_effect_by_uuid("LeftHandWeaponAttachmentAttach")
	elseif self:get().AttachedToWeapon.GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandWeaponAttachmentAttach")
		truegear.play_effect_by_uuid("RightHandWeaponAttachmentAttach")
	end
    SendMessage(self:get():GetFullName())
end

function MeleeDamage(self,MyComp,OtherActor,Hit,Stab,StabDamage,ActualDamage)
	if not self:get().AttachedToWeapon:IsValid() then
		return
	end
	if not self:get().AttachedToWeapon.Owner:IsValid() then
		return
	end
	if self:get().AttachedToWeapon.Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().AttachedToWeapon.GrippingController:IsValid() then
		return
	end
	if not OtherActor:get().Controller:IsValid() then
		return
	end
	if ActualDamage:get() == 0 then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("MeleeDamage")		
	SendMessage(OtherActor:get():GetFullName())		
	SendMessage(tostring(Stab:get()))
	SendMessage(tostring(StabDamage:get()))
	SendMessage(tostring(ActualDamage:get()))
    SendMessage(self:get():GetFullName())
	if self:get().AttachedToWeapon.GripControllerSecondary:IsValid() then
		SendMessage("LeftHandMeleeHit")
		SendMessage("RightHandMeleeHit")
		truegear.play_effect_by_uuid("LeftHandMeleeHit")
		truegear.play_effect_by_uuid("RightHandMeleeHit")
		return
	end
	if self:get().AttachedToWeapon.GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandMeleeHit")
		truegear.play_effect_by_uuid("LeftHandMeleeHit")
	elseif self:get().AttachedToWeapon.GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandMeleeHit")
		truegear.play_effect_by_uuid("RightHandMeleeHit")
	end
	
end

function OnReviveShotUsed(self)
	SendMessage("--------------------------------")
	SendMessage("OnReviveShotUsed")		
	truegear.play_effect_by_uuid("Healing")
    SendMessage(self:get():GetFullName())
end

function SitPlayerInVehicle(self,PlayerPawn,Sit)
	if not PlayerPawn:get():IsValid() then
		return
	end
	if PlayerPawn:get():GetFullName() ~= playerName then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("SitPlayerInVehicle")	
	if Sit:get() then
		SendMessage("EnterVehicle")
		truegear.play_effect_by_uuid("EnterVehicle")
	else
		SendMessage("ExitVehicle")
		truegear.play_effect_by_uuid("ExitVehicle")
	end	
    SendMessage(PlayerPawn:get():GetFullName())
    SendMessage(tostring(Sit:get()))
    SendMessage(self:get():GetFullName())
end

function AddBlindness(self)
	if not self:get():IsValid() then
		return
	end
	if self:get():GetFullName() ~= playerName then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("Blindness")		
	truegear.play_effect_by_uuid("Blindness")
    SendMessage(self:get():GetFullName())
end

function LerpPumpMeshTimeline__FinishedFunc(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandShotgunLerpPump")
		truegear.play_effect_by_uuid("LeftHandShotgunLerpPump")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandShotgunLerpPump")
		truegear.play_effect_by_uuid("RightHandShotgunLerpPump")
	end
	SendMessage("LerpPumpMeshTimeline__FinishedFunc")		
    SendMessage(self:get():GetFullName())
end





function BndEvt__ActivatableRopeClimber_EndVRButton_K2Node_ComponentBoundEvent_2_VRButtonStateChangedSignature__DelegateSignature(self,ButtonState,InteractingActor,InteractingComponent)
	if not InteractingActor:get():IsValid() then
		return
	end
	if InteractingActor:get():GetFullName() ~= playerName then
		return
	end
	if string.find(InteractingComponent:get():GetFullName(),"Left") then
		SendMessage("LeftHandPressButton")	
		truegear.play_effect_by_uuid("LeftHandPressButton")
	elseif string.find(InteractingComponent:get():GetFullName(),"Right") then
		SendMessage("RightHandPressButton")	
		truegear.play_effect_by_uuid("RightHandPressButton")
	end		
end

function BndEvt__VRButton_K2Node_ComponentBoundEvent_0_VRButtonStateChangedSignature__DelegateSignature(self,ButtonState,InteractingActor,InteractingComponent)
	if not InteractingActor:get():IsValid() then
		return
	end
	if InteractingActor:get():GetFullName() ~= playerName then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("BndEvt__VRButton_K2Node_ComponentBoundEvent_0_VRButtonStateChangedSignature__DelegateSignature")	
	if string.find(InteractingComponent:get():GetFullName(),"Left") then
		SendMessage("LeftHandPressButton")	
		truegear.play_effect_by_uuid("LeftHandPressButton")
	elseif string.find(InteractingComponent:get():GetFullName(),"Right") then
		SendMessage("RightHandPressButton")	
		truegear.play_effect_by_uuid("RightHandPressButton")
	end	
    SendMessage(tostring(ButtonState:get()))
    SendMessage(self:get():GetFullName())
    SendMessage(InteractingActor:get():GetFullName())
    SendMessage(InteractingComponent:get():GetFullName())
end

function AmmoBoxRemoveAmmo(self,WeaponCategory,Ammo)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then
		return
	end
	if Ammo:get() <= 0 then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("AmmoBoxRemoveAmmo")	
	truegear.play_effect_by_uuid("BellySlotInputItem")
    SendMessage(self:get():GetFullName())
    SendMessage(self:get().Owner:GetFullName())
    SendMessage(tostring(WeaponCategory:get()))
    SendMessage(tostring(Ammo:get()))
end

function Recoil(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("GrenadeLauncherRecoil")	
	truegear.play_effect_by_uuid("LeftHandShotgunShoot")
	truegear.play_effect_by_uuid("RightHandShotgunShoot")
end

function PlayHapticEffect(self)
	if playerName == self:get().Pawn:GetFullName() then
		return
	end
	playerName = self:get().Pawn:GetFullName()	
	playerID = ExtractPlayerId(playerName)
end

function SetOutOfPoolState_local(self,NewTransform,Owner,NewInstigator,NewHidden,NewActorEnableCollision)
	lastMagTime = os.clock()
end

function StartRopeClimber(self)
	if canRopeClimb then
		if isLastLeftClimb then
			isLeftHandRopeClimb = true
			SendMessage("--------------------------------")
			SendMessage("StartLeftHandRopeClimb")    
		else
			isRightHandRopeClimb = true
			SendMessage("--------------------------------")
			SendMessage("StartRightHandRopeClimb")   
		end
	end
	SendMessage(self:get():GetFullName())
end

function CancelRopeClimber(self)
	isLeftHandRopeClimb = false
	isRightHandRopeClimb = false
	SendMessage("--------------------------------")
	SendMessage("CancelRopeClimber")
    SendMessage(self:get():GetFullName())
end

function OnRep_RopeClimberState(self)
	if not canRopeClimb then
		return
	end
	if self:get().RopeClimberState == 2 or self:get().RopeClimberState == 4 then
		isLeftHandRopeClimb = false
		isRightHandRopeClimb = false
	end
	SendMessage("--------------------------------")
	SendMessage("OnRep_RopeClimberState")
    SendMessage(tostring(self:get().RopeClimberState))
    SendMessage(self:get():GetFullName())
end

function PlayImpactSound(self,Hit,Other)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("PlayImpactSound")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandMeleeHit")
		truegear.play_effect_by_uuid("LeftHandMeleeHit")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandMeleeHit")
		truegear.play_effect_by_uuid("RightHandMeleeHit")
	end
    SendMessage(self:get().GrippingController:GetFullName())
    -- SendMessage(Other:get():GetFullName())
    SendMessage(self:get():GetFullName())
end

function AutoReleasePin(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("AutoReleasePin")
	truegear.play_effect_by_uuid("LeftHandGrabItem")
	truegear.play_effect_by_uuid("RightHandGrabItem")
    SendMessage(self:get():GetFullName())
end

function SetMeleeSlotAttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("LeftHipSlotInputItem")
			truegear.play_effect_by_uuid("LeftHipSlotInputItem")
		else
			SendMessage("RightHipSlotInputItem")
			truegear.play_effect_by_uuid("RightHipSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("LeftHipSlotOutputItem")
			truegear.play_effect_by_uuid("LeftHipSlotOutputItem")
		else
			SendMessage("RightHipSlotOutputItem")
			truegear.play_effect_by_uuid("RightHipSlotOutputItem")
		end
	end
end

function SetGrenadeSlot3AttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("RightChestSlotInputItem")
			truegear.play_effect_by_uuid("RightChestSlotInputItem")
		else
			SendMessage("LeftChestSlotInputItem")
			truegear.play_effect_by_uuid("LeftChestSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("RightChestSlotOutputItem")
			truegear.play_effect_by_uuid("RightChestSlotOutputItem")
		else
			SendMessage("LeftChestSlotOutputItem")
			truegear.play_effect_by_uuid("LeftChestSlotOutputItem")
		end
	end
end

function SetGrenadeSlot2AttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("MidLeftChestSlotInputItem")
			truegear.play_effect_by_uuid("MidLeftChestSlotInputItem")
		else
			SendMessage("MidRightChestSlotInputItem")
			truegear.play_effect_by_uuid("MidRightChestSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("MidLeftChestSlotOutputItem")
			truegear.play_effect_by_uuid("MidLeftChestSlotOutputItem")
		else
			SendMessage("MidRightChestSlotOutputItem")
			truegear.play_effect_by_uuid("MidRightChestSlotOutputItem")
		end
	end
end

function SetGrenadeSlotAttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("LeftChestSlotInputItem")
			truegear.play_effect_by_uuid("LeftChestSlotInputItem")
		else
			SendMessage("RightChestSlotInputItem")
			truegear.play_effect_by_uuid("RightChestSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("LeftChestSlotOutputItem")
			truegear.play_effect_by_uuid("LeftChestSlotOutputItem")
		else
			SendMessage("RightChestSlotOutputItem")
			truegear.play_effect_by_uuid("RightChestSlotOutputItem")
		end
	end
end

function SetTertiarySlotAttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("SetTertiarySlotAttachedLocal")
	if item:get():IsValid() then
		SendMessage("BackSlotInputItem")
		truegear.play_effect_by_uuid("BackSlotInputItem")
	else
		SendMessage("BackSlotOutputItem")
		truegear.play_effect_by_uuid("BackSlotOutputItem")
	end
	SendMessage(tostring(item:get():IsValid()))
    SendMessage(self:get():GetFullName())
end

function SetSecondarySlotAttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("RightHipSlotInputItem")
			truegear.play_effect_by_uuid("RightHipSlotInputItem")
		else
			SendMessage("LeftHipSlotInputItem")
			truegear.play_effect_by_uuid("LeftHipSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("RightHipSlotOutputItem")
			truegear.play_effect_by_uuid("RightHipSlotOutputItem")
		else
			SendMessage("LeftHipSlotOutputItem")
			truegear.play_effect_by_uuid("LeftHipSlotOutputItem")
		end
	end
end

function SetPrimarySlotAttachedLocal(self,item)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	if item:get():IsValid() then
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("MidRightChestSlotInputItem")
			truegear.play_effect_by_uuid("MidRightChestSlotInputItem")
		else
			SendMessage("MidLeftChestSlotInputItem")
			truegear.play_effect_by_uuid("MidLeftChestSlotInputItem")
		end
	else
		if self:get().Options.IsRightHanded_19_6D9AF55B4BE02F4005002B99E225C48B then
			SendMessage("MidRightChestSlotOutputItem")
			truegear.play_effect_by_uuid("MidRightChestSlotOutputItem")
		else
			SendMessage("MidLeftChestSlotOutputItem")
			truegear.play_effect_by_uuid("MidLeftChestSlotOutputItem")
		end
	end
end

function ExplosionHaptics(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("ExplosionHaptics")
	truegear.play_effect_by_uuid("Explosion")
    SendMessage(self:get():GetFullName())
end

function ClimbingStarted_LocalPlayer(self,ClimbingHand)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	canRopeClimb = true
	SendMessage("--------------------------------")
	if ClimbingHand:get().MotionSource:ToString() == "Left" then
		isLastLeftClimb = true
		SendMessage("LeftHandGrabItem")
		truegear.play_effect_by_uuid("LeftHandGrabItem")
	elseif ClimbingHand:get().MotionSource:ToString() == "Right" then
		isLastLeftClimb = false
		SendMessage("RightHandGrabItem")
		truegear.play_effect_by_uuid("RightHandGrabItem")
	end
    SendMessage(ClimbingHand:get():GetFullName())
    SendMessage(self:get():GetFullName())
end

function ClimbingEnded_LocalPlayer(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	canRopeClimb = false
	SendMessage("--------------------------------")
	SendMessage("ClimbingEnded_LocalPlayer")
    SendMessage(self:get():GetFullName())
end

function AttachmentRelease(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandWeaponAttachmentRelease")
		truegear.play_effect_by_uuid("LeftHandWeaponAttachmentRelease")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandWeaponAttachmentRelease")
		truegear.play_effect_by_uuid("RightHandWeaponAttachmentRelease")
	end
    SendMessage(self:get():GetFullName())
end

function AttachmentAttach(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandWeaponAttachmentAttach")
		truegear.play_effect_by_uuid("LeftHandWeaponAttachmentAttach")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandWeaponAttachmentAttach")
		truegear.play_effect_by_uuid("RightHandWeaponAttachmentAttach")
	end
	SendMessage("AttachmentAttach")
    SendMessage(self:get():GetFullName())
end

function ChamberAmmo(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	if os.clock() - shootTime < 0.1 then
		return
	end
	SendMessage("--------------------------------")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandWeaponChamber")
		truegear.play_effect_by_uuid("LeftHandWeaponChamber")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandWeaponChamber")
		truegear.play_effect_by_uuid("RightHandWeaponChamber")
	end
	SendMessage("--------------------------------")
	SendMessage("ChamberAmmo")
    SendMessage(self:get():GetFullName())
end

function MeleeImpactParticlesLocal(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("MeleeImpactParticlesLocal")
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		SendMessage("LeftHandMeleeHit")
		truegear.play_effect_by_uuid("LeftHandMeleeHit")
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		SendMessage("RightHandMeleeHit")
		truegear.play_effect_by_uuid("RightHandMeleeHit")
	end
    SendMessage(self:get().GrippingController:GetFullName())
    SendMessage(self:get():GetFullName())
end

function OnJumped(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("Jump")
	truegear.play_effect_by_uuid("Jump")
    SendMessage(self:get():GetFullName())
end

function K2_OnStartCrouch(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("Crouch")
	truegear.play_effect_by_uuid("Crouch")
    SendMessage(self:get():GetFullName())
end

function K2_OnEndCrouch(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("Crouch")
	truegear.play_effect_by_uuid("Crouch")
    SendMessage(self:get():GetFullName())
end
 
local isHeartBeat = false
local canHealing = false
function UpdateHeartbeatSFX(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	if self:get().HPCurrent <= 0 then
		isHeartBeat = false
		canHealing = false
		return
	end
	if self:get().HPCurrent < self:get().HPStartByDifficulty * 0.375 then
		isHeartBeat = true
		canHealing = true
	else
		isHeartBeat = false
		if canHealing then
			SendMessage("--------------------------------")
			SendMessage("Healing")
			truegear.play_effect_by_uuid("Healing")
		end
		canHealing = false
	end
end

function RemoveAmmo(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("RemoveAmmo")
	truegear.play_effect_by_uuid("BellySlotInputItem")
    SendMessage(self:get().Owner:GetFullName())
    SendMessage(self:get():GetFullName())
end

function DieLocal(self)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	isHeartBeat = false
	canHealing = false
	isLeftHandLever = false
	isRightHandLever = false
	SendMessage("--------------------------------")
	SendMessage("PlayerDeath")
	truegear.play_effect_by_uuid("PlayerDeath")
    SendMessage(self:get():GetFullName())
end

function HandleDamageLocal(self,Damage,DamageType,DamageInstigator,DamageCauser)
	if not DamageCauser:get().Owner:IsValid() then
		return
	end
	if self:get():GetFullName() ~= playerName then 
		return
	end
	SendMessage("--------------------------------")
	SendMessage("HandleDamageLocal")
	if self:get():GetFullName() == DamageCauser:get():GetFullName() then
		SendMessage("FallDamage")
		truegear.play_effect_by_uuid("FallDamage")
		return
	end


	local camera = self:get():GetPropertyValue("Controller"):GetPropertyValue("PlayerCameraManager")
	if camera:IsValid() ~= true then
		SendMessage("camera is not found")
		return
	end
	local view = camera:GetPropertyValue("ViewTarget")
	if view:IsValid() ~= true then
		SendMessage("view is not found")
		return
	end
	playerYaw = view.POV.Rotation.Yaw

	local enemy = DamageCauser:get():GetPropertyValue('Owner')
	if enemy:IsValid() == false then 
		SendMessage("PoisonDamage")
		truegear.play_effect_by_uuid("PoisonDamage")
		SendMessage("enemy is not found")
		return
	end	
	SendMessage(DamageCauser:get():GetFullName())
	SendMessage(DamageCauser:get():GetPropertyValue("Owner"):GetFullName())

	local targetRotation = enemy:GetPropertyValue("TargetRotation")
	if targetRotation:IsValid() == true then
		local angleYaw = playerYaw - targetRotation.Yaw
		angleYaw = angleYaw + 180
		if angleYaw > 360 then 
			angleYaw = angleYaw - 360
		elseif angleYaw < 0 then
			angleYaw = 360 + angleYaw
		end
		
		SendMessage("DefaultDamage1," .. angleYaw .. ",0")
		PlayAngle("DefaultDamage",angleYaw,0)
		return
	end
	local enemyController = enemy:GetPropertyValue("Controller")
	if enemyController:IsValid() == false then
		SendMessage("enemyController is not found")
		return
	end
	local enemyPawn = enemyController:GetPropertyValue("Pawn")
	if enemyPawn:IsValid() == false then
		SendMessage("enemyPawn is not found")
		return
	end
	targetRotation = enemyPawn:GetPropertyValue("TargetRotation")
	if targetRotation:IsValid() == false then
		SendMessage("enemyPawn is not found")
		return
	end
	local angleYaw = playerYaw - targetRotation.Yaw
	angleYaw = angleYaw + 180
	if angleYaw > 360 then 
		angleYaw = angleYaw - 360
	elseif angleYaw < 0 then
		angleYaw = 360 + angleYaw
	end
	SendMessage("DefaultDamage2," .. angleYaw .. ",0")
	PlayAngle("DefaultDamage",angleYaw,0)
end

function FireProjectileLocal(self)
	if not self:get().Owner:IsValid() then
		return
	end
	if self:get().Owner:GetFullName() ~= playerName then 
		return
	end
	if not self:get().GrippingController:IsValid() then
		return
	end
	if os.clock() - shootTime < 0.1 then
		return
	end
	shootTime = os.clock()
	SendMessage("--------------------------------")
	if self:get().GripControllerSecondary:IsValid() then
		if self:get().WeaponCategory == 1 then
			SendMessage("LeftHandShotgunShoot")
			SendMessage("RightHandShotgunShoot")
			truegear.play_effect_by_uuid("LeftHandShotgunShoot")
			truegear.play_effect_by_uuid("RightHandShotgunShoot")
		elseif self:get().WeaponCategory == 2 then
			SendMessage("LeftHandSMGShoot")
			SendMessage("RightHandSMGShoot")
			truegear.play_effect_by_uuid("LeftHandSMGShoot")
			truegear.play_effect_by_uuid("RightHandSMGShoot")
		elseif self:get().WeaponCategory == 3 then
			SendMessage("LeftHandRifleShoot")
			SendMessage("RightHandRifleShoot")
			truegear.play_effect_by_uuid("LeftHandRifleShoot")
			truegear.play_effect_by_uuid("RightHandRifleShoot")
		elseif self:get().WeaponCategory == 4 then
			SendMessage("LeftHandSniperShoot")
			SendMessage("RightHandSniperShoot")
			truegear.play_effect_by_uuid("LeftHandSniperShoot")
			truegear.play_effect_by_uuid("RightHandSniperShoot")
		elseif self:get().WeaponCategory == 5 then
			SendMessage("LeftHandRPGShoot")
			SendMessage("RightHandRPGShoot")
			truegear.play_effect_by_uuid("LeftHandRPGShoot")
			truegear.play_effect_by_uuid("RightHandRPGShoot")
		elseif self:get().WeaponCategory == 6 then
			SendMessage("LeftHandTurretShoot")
			SendMessage("RightHandTurretShoot")
			truegear.play_effect_by_uuid("LeftHandTurretShoot")
			truegear.play_effect_by_uuid("RightHandTurretShoot")
		else
			SendMessage("LeftHandPistolShoot")
			SendMessage("RightHandPistolShoot")
			truegear.play_effect_by_uuid("LeftHandPistolShoot")
			truegear.play_effect_by_uuid("RightHandPistolShoot")
		end
		return
	end
	if self:get().GrippingController.MotionSource:ToString() == "Left" then
		if self:get().WeaponCategory == 1 then
			SendMessage("LeftHandShotgunShoot")
			truegear.play_effect_by_uuid("LeftHandShotgunShoot")
		elseif self:get().WeaponCategory == 2 then
			SendMessage("LeftHandSMGShoot")
			truegear.play_effect_by_uuid("LeftHandSMGShoot")
		elseif self:get().WeaponCategory == 3 then
			SendMessage("LeftHandRifleShoot")
			truegear.play_effect_by_uuid("LeftHandRifleShoot")
		elseif self:get().WeaponCategory == 4 then
			SendMessage("LeftHandSniperShoot")
			truegear.play_effect_by_uuid("LeftHandSniperShoot")
		elseif self:get().WeaponCategory == 5 then
			SendMessage("LeftHandRPGShoot")
			truegear.play_effect_by_uuid("LeftHandRPGShoot")
		elseif self:get().WeaponCategory == 6 then
			SendMessage("LeftHandTurretShoot")
			truegear.play_effect_by_uuid("LeftHandTurretShoot")
		else
			SendMessage("LeftHandPistolShoot")
			truegear.play_effect_by_uuid("LeftHandPistolShoot")
		end
	elseif self:get().GrippingController.MotionSource:ToString() == "Right" then
		if self:get().WeaponCategory == 1 then
			SendMessage("RightHandShotgunShoot")
			truegear.play_effect_by_uuid("RightHandShotgunShoot")
		elseif self:get().WeaponCategory == 2 then
			SendMessage("RightHandSMGShoot")
			truegear.play_effect_by_uuid("RightHandSMGShoot")
		elseif self:get().WeaponCategory == 3 then
			SendMessage("RightHandRifleShoot")
			truegear.play_effect_by_uuid("RightHandRifleShoot")
		elseif self:get().WeaponCategory == 4 then
			SendMessage("RightHandSniperShoot")
			truegear.play_effect_by_uuid("RightHandSniperShoot")
		elseif self:get().WeaponCategory == 5 then
			SendMessage("RightHandRPGShoot")
			truegear.play_effect_by_uuid("RightHandRPGShoot")
		elseif self:get().WeaponCategory == 6 then
			SendMessage("RightHandTurretShoot")
			truegear.play_effect_by_uuid("RightHandTurretShoot")
		else
			SendMessage("RightHandPistolShoot")
			truegear.play_effect_by_uuid("RightHandPistolShoot")
		end
	end
    SendMessage(tostring(self:get().WeaponCategory))
    SendMessage(self:get().GrippingController:GetFullName())
    SendMessage(self:get().GripControllerSecondary:GetFullName())
    SendMessage(self:get():GetFullName())
    SendMessage(self:get().WeaponCategory)
end

function OnGrabItem(self,hand)
	if self:get():GetFullName() ~= playerName then 
		return
	end
	if os.clock() - lastMagTime < 0.1 then
		SendMessage("--------------------------------")
		SendMessage("BellySlotOutputItem")
		truegear.play_effect_by_uuid("BellySlotOutputItem")
	end
	SendMessage("--------------------------------")
	if hand:get().MotionSource:ToString() == "Left" then
		SendMessage("LeftHandGrabItem")
		truegear.play_effect_by_uuid("LeftHandGrabItem")
	elseif hand:get().MotionSource:ToString() == "Right" then
		SendMessage("RightHandGrabItem")
		truegear.play_effect_by_uuid("RightHandGrabItem")
	end
	
	if resetAirStrikeHook and #hand:get().LocallyGrippedObjects > 0 and hand:get().LocallyGrippedObjects[1].GrippedObject:IsValid() and string.find(hand:get().LocallyGrippedObjects[1].GrippedObject:GetFullName(),"Airstrike") then 
		RegisterAirStrike()
		resetAirStrikeHook = false
	end
end

function LeftHandLever()
	if isLeftHandLever then
		SendMessage("--------------------------------")
		SendMessage("LeftHandLever")
		truegear.play_effect_by_uuid("LeftHandLever")
	end
end

function RightHandLever()
	if isRightHandLever then
		SendMessage("--------------------------------")
		SendMessage("RightHandLever")
		truegear.play_effect_by_uuid("RightHandLever")
	end
end

function LeftHandLaserShoot()
	if isLeftHandLaserShoot then
		SendMessage("--------------------------------")
		SendMessage("LeftHandLaserShoot")
		truegear.play_effect_by_uuid("LeftHandLaserShoot")
	end
end

function RightHandLaserShoot()
	if isRightHandLaserShoot then
		SendMessage("--------------------------------")
		SendMessage("RightHandLaserShoot")
		truegear.play_effect_by_uuid("RightHandLaserShoot")
	end
end

function LeftHandRopeClimber()
	if isLeftHandRopeClimb then
		SendMessage("--------------------------------")
		SendMessage("LeftHandRopeClimber")
		truegear.play_effect_by_uuid("LeftHandRopeClimber")
	end
end

function RightHandRopeClimber()
	if isRightHandRopeClimb then
		SendMessage("--------------------------------")
		SendMessage("RightHandRopeClimber")
		truegear.play_effect_by_uuid("RightHandRopeClimber")
	end
end

function HeartBeat()
	if isHeartBeat then
		SendMessage("--------------------------------")
		SendMessage("HeartBeat")
		truegear.play_effect_by_uuid("HeartBeat")
	end
end


truegear.seek_by_uuid("DefaultDamage")
truegear.init("2719740", "Zero Caliber 2")


function CheckPlayerSpawned()
	RegisterHook("/Script/Engine.PlayerController:ClientRestart", function()
		if resetHook then
			local ran, errorMsg = pcall(RegisterHooks)
			if ran then
				SendMessage("--------------------------------")
				SendMessage("HeartBeat")
				truegear.play_effect_by_uuid("HeartBeat")
				resetHook = false
			else
				print(errorMsg)
			end
		end		
	end)
end

SendMessage("TrueGear Mod is Loaded");
CheckPlayerSpawned()


LoopAsync(100, LeftHandLever)
LoopAsync(100, RightHandLever)
LoopAsync(100, LeftHandLaserShoot)
LoopAsync(100, RightHandLaserShoot)
LoopAsync(150, LeftHandRopeClimber)
LoopAsync(150, RightHandRopeClimber)
LoopAsync(500, HeartBeat)