return function(ctx)
	ctx.el.Slider=function(parent,text,min,max,def,cb,opts)
		opts=opts or {}
		local key=ctx.rawKey(opts.Flag~=nil and opts.Flag or text)
		local K,C=ctx.K,ctx.C
		local h=opts.Height or K.EL_H
		local r=opts.Radius or 10
		local z=opts.ZIndex or 7
		local ts=opts.TextSize or 11
		local val=math.clamp(math.floor((def or min)+.5),min,max)

		local box=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,h),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=z
		})
		ctx.round(box,r)
		ctx.strokeOf(box)
		local tl=ctx.lbl(box,ctx.tr(text),UDim2.new(1,-56,0,14),UDim2.fromOffset(10,3),C.TXT,ts,Enum.Font.GothamMedium,nil,z+1)
		ctx.bindText(tl,text)

		local valBox=ctx.mk("TextBox",box,{
			Size=UDim2.fromOffset(38,14),
			Position=UDim2.new(1,-46,0,3),
			BackgroundColor3=Color3.fromRGB(27,27,32),
			BorderSizePixel=0,
			Text=tostring(val),
			TextColor3=Color3.fromRGB(205,205,212),
			TextSize=10,
			Font=Enum.Font.GothamMedium,
			ClearTextOnFocus=false,
			ZIndex=z+2
		})
		ctx.round(valBox,4)

		local hit=ctx.mk("TextButton",box,{
			Size=UDim2.new(1,-16,0,16),
			Position=UDim2.fromOffset(8,h-17),
			BackgroundTransparency=1,
			Text="",
			AutoButtonColor=false,
			ZIndex=z+2
		})

		local track=ctx.mk("Frame",hit,{
			AnchorPoint=Vector2.new(0,.5),
			Position=UDim2.fromScale(0,.5),
			Size=UDim2.new(1,0,0,4),
			BackgroundColor3=C.TRACK,
			BorderSizePixel=0,
			ZIndex=z+1
		})
		ctx.round(track,2)

		local p0=(val-min)/math.max(1,max-min)
		local fill=ctx.mk("Frame",track,{Size=UDim2.fromScale(p0,1),BackgroundColor3=C.FILL,BorderSizePixel=0,ZIndex=z+2})
		ctx.round(fill,2)

		local knob=ctx.mk("Frame",track,{
			AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(p0,.5),
			Size=UDim2.fromOffset(10,10),
			BackgroundColor3=C.KNOB,
			BorderSizePixel=0,
			ZIndex=z+3
		})
		ctx.round(knob,5)

		local function set(n,fire)
			val=math.clamp(math.floor(n+.5),min,max)
			local p=(val-min)/math.max(1,max-min)
			valBox.Text=tostring(val)
			fill.Size=UDim2.fromScale(p,1)
			knob.Position=UDim2.fromScale(p,.5)
			if opts.Bindable then ctx.syncBindState(key) end
			if fire and cb then cb(val) end
		end

		valBox.FocusLost:Connect(function()
			local n=tonumber(valBox.Text)
			if n then set(n,true) else valBox.Text=tostring(val) end
		end)

		ctx.bindDrag(hit,function(pos)
			local rel=math.clamp((pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
			set(min+(max-min)*rel,true)
		end)

		if opts.Flag~=false then
			ctx.cfgReg[key]={get=function() return val end,set=function(v) if tonumber(v) then set(tonumber(v),true) end end}
		end
		ctx.regSearch(parent,text,box)

		if opts.Bindable then
			ctx.regBind(key,text,"slider",function()
				ctx.openPopup(text,244,114,function(body)
					local pBox=ctx.mk("TextBox",body,{
						Size=UDim2.fromOffset(52,20),
						Position=UDim2.new(1,-52,0,2),
						BackgroundColor3=Color3.fromRGB(24,24,28),
						BorderSizePixel=0,
						Text=tostring(val),
						TextColor3=C.TXT,
						TextSize=11,
						Font=Enum.Font.GothamMedium,
						ClearTextOnFocus=false,
						ZIndex=44
					})
					ctx.round(pBox,6)
					ctx.strokeOf(pBox,Color3.fromRGB(42,42,48))
					ctx.lbl(body,min.." - "..max,UDim2.fromOffset(120,20),UDim2.fromOffset(2,2),C.SUB,11,Enum.Font.Gotham,nil,44)

					local pHit=ctx.mk("TextButton",body,{
						Size=UDim2.new(1,0,0,22),
						Position=UDim2.fromOffset(0,28),
						BackgroundTransparency=1,
						Text="",
						AutoButtonColor=false,
						ZIndex=45
					})
					local pTrack=ctx.mk("Frame",pHit,{
						AnchorPoint=Vector2.new(0,.5),
						Position=UDim2.fromScale(0,.5),
						Size=UDim2.new(1,0,0,6),
						BackgroundColor3=C.TRACK,
						BorderSizePixel=0,
						ZIndex=44
					})
					ctx.round(pTrack,3)
					local pp=(val-min)/math.max(1,max-min)
					local pFill=ctx.mk("Frame",pTrack,{Size=UDim2.fromScale(pp,1),BackgroundColor3=C.FILL,BorderSizePixel=0,ZIndex=45})
					ctx.round(pFill,3)
					local pKnob=ctx.mk("Frame",pTrack,{
						AnchorPoint=Vector2.new(.5,.5),
						Position=UDim2.fromScale(pp,.5),
						Size=UDim2.fromOffset(13,13),
						BackgroundColor3=C.KNOB,
						BorderSizePixel=0,
						ZIndex=46
					})
					ctx.round(pKnob,7)

					local function syncPop(n)
						set(n,true)
						local p=(val-min)/math.max(1,max-min)
						pBox.Text=tostring(val)
						pFill.Size=UDim2.fromScale(p,1)
						pKnob.Position=UDim2.fromScale(p,.5)
					end
					pBox.FocusLost:Connect(function()
						local n=tonumber(pBox.Text)
						if n then syncPop(n) else pBox.Text=tostring(val) end
					end)
					ctx.bindDrag(pHit,function(pos)
						local rel=math.clamp((pos.X-pTrack.AbsolutePosition.X)/math.max(1,pTrack.AbsoluteSize.X),0,1)
						syncPop(min+(max-min)*rel)
					end)
				end,false)
			end,{getVal=function() return val end})
		end

		return {
			Set=function(_,n,fire) set(n,fire~=false) end,
			Get=function() return val end
		}
	end
end
