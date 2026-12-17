return function(ctx)
	local K,C=ctx.K,ctx.C

	function ctx.openColorPopup(title,initCol,onChange,anchored)
		local col=initCol or Color3.fromRGB(215,92,92)
		local h,s,v=col:ToHSV()

		ctx.openPopup(title,264,208,function(body)
			local svWrap=ctx.mk("Frame",body,{Size=UDim2.fromOffset(110,110),Position=UDim2.fromOffset(0,2),BackgroundTransparency=1,ZIndex=44})
			local svBox=ctx.mk("TextButton",svWrap,{
				Size=UDim2.fromScale(1,1),
				BackgroundColor3=Color3.fromHSV(h,1,1),
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ClipsDescendants=true,
				ZIndex=44
			})
			ctx.round(svBox,55)

			local wl=ctx.mk("Frame",svBox,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=45})
			ctx.round(wl,55)
			ctx.mk("UIGradient",wl,{Transparency=NumberSequence.new(0,1)})

			local bl=ctx.mk("Frame",svBox,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,ZIndex=46})
			ctx.round(bl,55)
			ctx.mk("UIGradient",bl,{Rotation=90,Transparency=NumberSequence.new(1,0)})

			local svDot=ctx.mk("Frame",svWrap,{
				AnchorPoint=Vector2.new(.5,.5),
				Size=UDim2.fromOffset(12,12),
				BackgroundColor3=col,
				BorderSizePixel=0,
				ZIndex=48
			})
			ctx.round(svDot,6)
			ctx.strokeOf(svDot,Color3.new(1,1,1),1.5)

			local hueBar=ctx.mk("TextButton",body,{
				Size=UDim2.fromOffset(14,110),
				Position=UDim2.fromOffset(122,2),
				BackgroundColor3=Color3.new(1,1,1),
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=44
			})
			ctx.round(hueBar,7)
			ctx.mk("UIGradient",hueBar,{
				Rotation=90,
				Color=ColorSequence.new({
					ColorSequenceKeypoint.new(0,Color3.fromHSV(0,1,1)),
					ColorSequenceKeypoint.new(.17,Color3.fromHSV(.17,1,1)),
					ColorSequenceKeypoint.new(.33,Color3.fromHSV(.33,1,1)),
					ColorSequenceKeypoint.new(.5,Color3.fromHSV(.5,1,1)),
					ColorSequenceKeypoint.new(.67,Color3.fromHSV(.67,1,1)),
					ColorSequenceKeypoint.new(.83,Color3.fromHSV(.83,1,1)),
					ColorSequenceKeypoint.new(1,Color3.fromHSV(1,1,1))
				})
			})

			local hueKnob=ctx.mk("Frame",hueBar,{
				AnchorPoint=Vector2.new(.5,.5),
				Size=UDim2.fromOffset(18,8),
				BackgroundColor3=C.KNOB,
				BorderSizePixel=0,
				ZIndex=46
			})
			ctx.round(hueKnob,4)
			ctx.strokeOf(hueKnob,Color3.new(0,0,0))

			local function rgbBox(tag,y)
				local f=ctx.mk("Frame",body,{Size=UDim2.fromOffset(96,30),Position=UDim2.fromOffset(148,y),BackgroundColor3=C.BG,BorderSizePixel=0,ZIndex=44})
				ctx.round(f,8)
				ctx.strokeOf(f,C.STROKE)
				ctx.lbl(f,tag,UDim2.fromOffset(22,30),UDim2.fromOffset(8,0),C.SUB,11,Enum.Font.GothamSemibold,nil,45)
				return ctx.mk("TextBox",f,{
					Size=UDim2.new(1,-34,1,0),
					Position=UDim2.fromOffset(28,0),
					BackgroundTransparency=1,
					BorderSizePixel=0,
					Text="0",
					TextColor3=C.TXT,
					TextSize=11,
					Font=Enum.Font.GothamMedium,
					TextXAlignment=Enum.TextXAlignment.Right,
					ClearTextOnFocus=false,
					ZIndex=45
				})
			end

			local rB,gB,bB=rgbBox("R",2),rgbBox("G",42),rgbBox("B",82)

			local prev=ctx.mk("Frame",body,{Size=UDim2.fromOffset(26,26),Position=UDim2.fromOffset(0,124),BackgroundColor3=col,BorderSizePixel=0,ZIndex=44})
			ctx.round(prev,13)
			ctx.strokeOf(prev,C.STROKE)

			local hexWrap=ctx.mk("Frame",body,{Size=UDim2.fromOffset(210,26),Position=UDim2.fromOffset(34,124),BackgroundColor3=C.BG,BorderSizePixel=0,ZIndex=44})
			ctx.round(hexWrap,8)
			ctx.strokeOf(hexWrap,C.STROKE)

			local hexBox=ctx.mk("TextBox",hexWrap,{
				Size=UDim2.new(1,-16,1,0),
				Position=UDim2.fromOffset(8,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				TextColor3=C.TXT,
				TextSize=12,
				Font=Enum.Font.GothamMedium,
				ClearTextOnFocus=false,
				ZIndex=45
			})

			local function sync(fire)
				col=Color3.fromHSV(h,s,v)
				svBox.BackgroundColor3=Color3.fromHSV(h,1,1)
				local dx,dy=s*2-1,(1-v)*2-1
				local l=math.sqrt(dx*dx+dy*dy)
				if l>1 then dx/=l dy/=l end
				svDot.Position=UDim2.fromScale(.5+dx*.5,.5+dy*.5)
				svDot.BackgroundColor3=col
				hueKnob.Position=UDim2.fromScale(.5,h)
				prev.BackgroundColor3=col
				rB.Text=tostring(math.floor(col.R*255+.5))
				gB.Text=tostring(math.floor(col.G*255+.5))
				bB.Text=tostring(math.floor(col.B*255+.5))
				hexBox.Text="#"..col:ToHex():upper()
				if fire and onChange then onChange(col) end
			end
			sync(false)

			local function onRgb()
				local r,g,b=tonumber(rB.Text),tonumber(gB.Text),tonumber(bB.Text)
				if r and g and b then
					h,s,v=Color3.fromRGB(math.clamp(r,0,255),math.clamp(g,0,255),math.clamp(b,0,255)):ToHSV()
					sync(true)
				else
					sync(false)
				end
			end
			rB.FocusLost:Connect(onRgb)
			gB.FocusLost:Connect(onRgb)
			bB.FocusLost:Connect(onRgb)

			hexBox.FocusLost:Connect(function()
				local c=hexBox.Text:gsub("#",""):gsub("%s","")
				if #c==6 and c:match("^[0-9a-fA-F]+$") then
					h,s,v=Color3.fromRGB(tonumber(c:sub(1,2),16),tonumber(c:sub(3,4),16),tonumber(c:sub(5,6),16)):ToHSV()
					sync(true)
				else
					hexBox.Text="#"..col:ToHex():upper()
				end
			end)

			ctx.bindDrag(svBox,function(pos)
				local rad=svBox.AbsoluteSize.X*.5
				local dx=pos.X-(svBox.AbsolutePosition.X+rad)
				local dy=pos.Y-(svBox.AbsolutePosition.Y+svBox.AbsoluteSize.Y*.5)
				local d=math.sqrt(dx*dx+dy*dy)
				if d>rad and d>0 then dx=dx/d*rad dy=dy/d*rad end
				s=math.clamp((dx+rad)/(rad*2),0,1)
				v=math.clamp(1-(dy+rad)/(rad*2),0,1)
				sync(true)
			end)

			ctx.bindDrag(hueBar,function(pos)
				h=math.clamp((pos.Y-hueBar.AbsolutePosition.Y)/math.max(1,hueBar.AbsoluteSize.Y),0,1)
				sync(true)
			end)
		end,anchored~=false)
	end

	ctx.el.Colorpicker=function(parent,text,def,cb,opts)
		opts=opts or {}
		local key=ctx.rawKey(opts.Flag~=nil and opts.Flag or text)
		local h=opts.Height or K.EL_H
		local r=opts.Radius or 10
		local z=opts.ZIndex or 7
		local ts=opts.TextSize or 12
		local col=def or Color3.fromRGB(215,92,92)

		local row=ctx.mk("TextButton",parent,{
			Size=UDim2.new(1,0,0,h),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=z
		})
		ctx.round(row,r)
		ctx.strokeOf(row)
		ctx.hoverBg(row,C.BG,C.HOV)
		local tl=ctx.lbl(row,ctx.tr(text),UDim2.new(1,-46,1,0),UDim2.fromOffset(10,0),C.TXT,ts,Enum.Font.GothamMedium,nil,z+1)
		ctx.bindText(tl,text)

		local swatch=ctx.mk("ImageLabel",row,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-10,.5,0),
			Size=UDim2.fromOffset(16,16),
			BackgroundTransparency=1,
			Image=K.PALETTE or "rbxassetid://10734910430",
			ImageColor3=col,
			ScaleType=Enum.ScaleType.Fit,
			ZIndex=z+1
		})

		local function setCol(c,fire)
			col=c
			swatch.ImageColor3=col
			if opts.Bindable then ctx.syncBindState(key) end
			if fire and cb then cb(col) end
		end

		local function openIt(anchored)
			ctx.openColorPopup(text,col,function(c) setCol(c,true) end,anchored)
		end

		row.Activated:Connect(function() openIt(true) end)

		if opts.Flag~=false then
			ctx.cfgReg[key]={
				get=function() return {c={col.R,col.G,col.B}} end,
				set=function(t) if type(t)=="table" and t.c then setCol(Color3.new(t.c[1],t.c[2],t.c[3]),true) end end
			}
		end
		ctx.regSearch(parent,text,row)
		if opts.Bindable then
			ctx.regBind(key,text,"color",function() openIt(false) end,{getColor=function() return col end})
		end

		return {
			Set=function(_,c,fire) setCol(c,fire~=false) end,
			Get=function() return col end
		}
	end
end
