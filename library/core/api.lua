return function(ctx)
	local K,S,player=ctx.K,ctx.S,ctx.player

	function ctx.startApi()
		if type(K.API)~="string" or not K.API:match("^https?://") or K.API:find("YOUR-DOMAIN",1,true) then
			return
		end
		local baseUrl=K.API:gsub("/+$","")
		local exec=ctx.getExec() or "Unknown"

		local function handleCmd(cmd)
			if type(cmd)~="table" then return end
			local act=cmd.action
			if act=="kick" then
				player:Kick(tostring(cmd.reason or "Kicked by Onion Admin"))
			elseif act=="ban" then
				local r=tostring(cmd.reason or "Banned from Onion")
				if ctx.onion.Parent then ctx.onion:Destroy() end
				player:Kick("Onion Ban: "..r)
			elseif act=="notify" then
				ctx.notify(tostring(cmd.text or ""),tonumber(cmd.dur) or 4)
			elseif act=="unload" then
				ctx.unloadMenu()
			elseif act=="rejoin" then
				pcall(S.TPS.TeleportToPlaceInstance,S.TPS,game.PlaceId,game.JobId,player)
			end
		end

		task.spawn(function()
			while ctx.onion.Parent and not ctx.closing do
				local payload=S.HS:JSONEncode({
					sessionId=ctx.sessionId,
					userId=player.UserId,
					name=player.Name,
					displayName=player.DisplayName,
					placeId=game.PlaceId,
					jobId=game.JobId,
					executor=exec,
					version=K.VER,
					isCreator=ctx.isCreator
				})
				local res=ctx.httpReq({
					Url=baseUrl.."/api/client/ping",
					Method="POST",
					Headers={
						["Content-Type"]="application/json",
						["X-Api-Key"]=K.API_KEY
					},
					Body=payload
				})
				if res and type(res.Body)=="string" and res.Body~="" then
					local ok,data=pcall(S.HS.JSONDecode,S.HS,res.Body)
					if ok and type(data)=="table" then
						if data.banned and not ctx.isCreator then
							local r=tostring(data.reason or "Banned")
							if ctx.onion.Parent then ctx.onion:Destroy() end
							player:Kick("Onion Ban: "..r)
							return
						end
						if data.maintenance and not ctx.isCreator then
							ctx.notify(tostring(data.maintenanceMsg or "Script is under maintenance"),4)
							task.wait(1.5)
							ctx.unloadMenu()
							return
						end
						if type(data.role)=="table" and ctx.setRoleDisplay then
							ctx.setRoleDisplay(data.role.title,data.role.color)
						end
						if type(data.commands)=="table" then
							for _,cmd in ipairs(data.commands) do
								handleCmd(cmd)
							end
						end
					end
				end
				task.wait(3.5)
			end
		end)
	end
end
