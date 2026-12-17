return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,hoverBg,attachButtonSheen,addScrollFade=
		ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.hoverBg,ctx.attachButtonSheen,ctx.addScrollFade
	local K,C,tr,rawKey,lowerU,matchQuery=ctx.K,ctx.C,ctx.tr,ctx.rawKey,ctx.lowerU,ctx.matchQuery

	return function(mOpts)
		mOpts=mOpts or {}
		local winTitle=mOpts.Title or {"ESP","ESP"}
		local leftTitle=mOpts.LeftTitle or {"Targets","Объекты"}
		local rightTitle=mOpts.RightTitle or {"Settings","Настройки"}
		local winW=mOpts.Width or 408
		local winH=mOpts.Height or 262

		local leftItems={}
		local rightItems={}
		local activeSyncs={}

		local function getSelectedList(optsList,chosen)
			local out={}
			for _,o in ipairs(optsList) do
				local k=rawKey(o)
				if chosen[k] then table.insert(out,k) end
			end
			return out
		end

		local function displayForOpt(optsList,k)
			for _,o in ipairs(optsList) do
				if rawKey(o)==k then return tr(o) end
			end
			return tr(k or "None")
		end

		local api={}

		function api:AddEspToggle(label,o)
			o=o or {}
			local flag=rawKey(o.Flag~=nil and o.Flag or label)
			local item={
				label=label,
				flag=flag,
				state=o.Default==true,
				color=o.Color,
				options=o.Options,
				chosen={},
				onToggle=o.OnToggle,
				onColor=o.OnColor,
				onOptions=o.OnOptions,
				bindable=o.Bindable==true
			}
			if item.options and type(o.DefaultOptions)=="table" then
				for _,v in ipairs(o.DefaultOptions) do item.chosen[rawKey(v)]=true end
			end

			local function setState(v,fire)
				item.state=v==true
				if activeSyncs[item] then activeSyncs[item]() end
				if item.bindable then ctx.syncBindState(flag) end
				if fire and item.onToggle then item.onToggle(item.state) end
			end

			local function setColor(col,fire)
				item.color=col
				if activeSyncs[item] then activeSyncs[item]() end
				if fire and item.onColor then item.onColor(col) end
			end

			local function setOptions(list,fire)
				if not item.options then return end
				table.clear(item.chosen)
				if type(list)=="table" then
					for _,v in ipairs(list) do item.chosen[rawKey(v)]=true end
				end
				if fire and item.onOptions then item.onOptions(getSelectedList(item.options,item.chosen)) end
			end

			if o.Flag~=false then
				ctx.cfgReg["ESP_"..flag]={
					get=function()
						return {
							on=item.state,
							c=item.color and {item.color.R,item.color.G,item.color.B} or nil,
							opts=item.options and getSelectedList(item.options,item.chosen) or nil
						}
					end,
					set=function(t)
						if type(t)~="table" then return end
						if t.on~=nil then setState(t.on,true) end
						if type(t.c)=="table" then setColor(Color3.new(t.c[1],t.c[2],t.c[3]),true) end
						if type(t.opts)=="table" then setOptions(t.opts,true) end
					end
				}
			end

			if item.bindable then
				ctx.regBind(flag,label,"toggle",function() setState(not item.state,true) end,{getState=function() return item.state end})
			end

			table.insert(leftItems,item)
			return {
				Set=function(_,v,fire) setState(v,fire~=false) end,
				Get=function() return item.state end,
				SetColor=function(_,c,fire) setColor(c,fire~=false) end,
				SetOptions=function(_,l,fire) setOptions(l,fire~=false) end
			}
		end

		function api:AddDropdown(label,listSrc,def,multi,cb,o)
			o=o or {}
			local flag=rawKey(o.Flag~=nil and o.Flag or label)
			local item={
				kind="dropdown",
				label=label,
				list=listSrc,
				multi=multi==true,
				sel=not multi and (def and rawKey(def) or (type(listSrc)=="table" and listSrc[1] and rawKey(listSrc[1])) or "None") or nil,
				chosen={},
				cb=cb,
				flag=flag
			}
			if item.multi and type(def)=="table" then
				for _,v in ipairs(def) do item.chosen[rawKey(v)]=true end
			end

			local function getList()
				return type(item.list)=="function" and item.list() or item.list
			end

			local function set(v,fire)
				if item.multi then
					table.clear(item.chosen)
					if type(v)=="table" then
						for _,x in ipairs(v) do item.chosen[rawKey(x)]=true end
					end
					if activeSyncs[item] then activeSyncs[item]() end
					if fire and item.cb then item.cb(getSelectedList(getList(),item.chosen)) end
				else
					item.sel=v and rawKey(v) or "None"
					if activeSyncs[item] then activeSyncs[item]() end
					if fire and item.cb then item.cb(item.sel) end
				end
			end

			if o.Flag~=false then
				ctx.cfgReg[flag]={
					get=function()
						if item.multi then return getSelectedList(getList(),item.chosen) end
						return item.sel
					end,
					set=function(v) set(v,true) end
				}
			end

			table.insert(rightItems,item)
			return {
				Set=function(_,v,fire) set(v,fire~=false) end,
				Get=function() return item.multi and getSelectedList(getList(),item.chosen) or item.sel end
			}
		end

		function api:AddSlider(label,min,max,def,cb,o)
			o=o or {}
			local flag=rawKey(o.Flag~=nil and o.Flag or label)
			local item={
				kind="slider",
				label=label,
				min=min,
				max=max,
				val=math.clamp(math.floor((def or min)+.5),min,max),
				cb=cb,
				flag=flag
			}

			local function set(n,fire)
				item.val=math.clamp(math.floor(n+.5),item.min,item.max)
				if activeSyncs[item] then activeSyncs[item]() end
				if fire and item.cb then item.cb(item.val) end
			end

			if o.Flag~=false then
				ctx.cfgReg[flag]={
					get=function() return item.val end,
					set=function(v) if tonumber(v) then set(tonumber(v),true) end end
				}
			end

			table.insert(rightItems,item)
			return {
				Set=function(_,n,fire) set(n,fire~=false) end,
				Get=function() return item.val end
			}
		end

		function api:AddToggle(label,def,cb,o)
			o=o or {}
			local flag=rawKey(o.Flag~=nil and o.Flag or label)
			local item={
				kind="toggle",
				label=label,
				state=def==true,
				cb=cb,
				flag=flag,
				bindable=o.Bindable==true
			}

			local function set(v,fire)
				item.state=v==true
				if activeSyncs[item] then activeSyncs[item]() end
				if item.bindable then ctx.syncBindState(flag) end
				if fire and item.cb then item.cb(item.state) end
			end

			if o.Flag~=false then
				ctx.cfgReg[flag]={get=function() return item.state end,set=function(v) set(v,true) end}
			end
			if item.bindable then
				ctx.regBind(flag,label,"toggle",function() set(not item.state,true) end,{getState=function() return item.state end})
			end

			table.insert(rightItems,item)
			return {
				Set=function(_,v,fire) set(v,fire~=false) end,
				Get=function() return item.state end
			}
		end

		function api:AddColorpicker(label,def,cb,o)
			o=o or {}
			local flag=rawKey(o.Flag~=nil and o.Flag or label)
			local item={
				kind="color",
				label=label,
				color=def or Color3.fromRGB(215,92,92),
				onColor=cb,
				flag=flag
			}

			local function set(c,fire)
				item.color=c
				if activeSyncs[item] then activeSyncs[item]() end
				if fire and item.onColor then item.onColor(c) end
			end

			if o.Flag~=false then
				ctx.cfgReg[flag]={
					get=function() return {c={item.color.R,item.color.G,item.color.B}} end,
					set=function(t) if type(t)=="table" and t.c then set(Color3.new(t.c[1],t.c[2],t.c[3]),true) end end
				}
			end

			table.insert(rightItems,item)
			return {
				Set=function(_,c,fire) set(c,fire~=false) end,
				Get=function() return item.color end
			}
		end

		function api:AddButton(label,cb)
			local item={kind="button",label=label,cb=cb}
			table.insert(rightItems,item)
			return {Fire=function() if cb then cb() end end}
		end

		function api:Open()
			ctx.openPopup(winTitle,winW,winH,function(body)
				table.clear(activeSyncs)

				local oldSub=ctx.popupCard:FindFirstChild("EspSubLayer")
				if oldSub then oldSub:Destroy() end

				local subTweens={}
				local subOpen,subSeq=false,0

				local subLayer=mk("TextButton",ctx.popupCard,{
					Name="EspSubLayer",
					Size=UDim2.fromScale(1,1),
					BackgroundColor3=Color3.new(0,0,0),
					BackgroundTransparency=1,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					Visible=false,
					ZIndex=52
				})
				round(subLayer,18)

				local subCanvas=mk("CanvasGroup",subLayer,{
					AnchorPoint=Vector2.new(.5,.5),
					Position=UDim2.fromScale(.5,.5),
					Size=UDim2.fromOffset(244+K.PAD*2,236+K.PAD*2),
					BackgroundTransparency=1,
					GroupTransparency=1,
					ZIndex=53
				})

				local subCard=mk("Frame",subCanvas,{
					AnchorPoint=Vector2.new(.5,.5),
					Position=UDim2.fromScale(.5,.5),
					Size=UDim2.fromOffset(244,236),
					BackgroundColor3=Color3.fromRGB(13,13,15),
					BorderSizePixel=0,
					Active=true,
					ZIndex=54
				})
				round(subCard,18)
				addSoftGlow(subCard,18,true)

				local subTitle=lbl(subCard,"",UDim2.new(1,-46,0,28),UDim2.fromOffset(14,6),C.TXT,13,Enum.Font.GothamSemibold,nil,55)
				local subClose=mk("TextButton",subCard,{
					Size=UDim2.fromOffset(26,26),
					Position=UDim2.new(1,-32,0,7),
					BackgroundTransparency=1,
					Text="×",
					TextColor3=C.SUB,
					TextSize=22,
					Font=Enum.Font.GothamBold,
					AutoButtonColor=false,
					ZIndex=55
				})
				mk("Frame",subCard,{
					Size=UDim2.new(1,-24,0,1),
					Position=UDim2.fromOffset(12,38),
					BackgroundColor3=Color3.fromRGB(30,30,34),
					BorderSizePixel=0,
					ZIndex=55
				})
				local subBody=mk("Frame",subCard,{
					Size=UDim2.new(1,-20,1,-58),
					Position=UDim2.fromOffset(10,48),
					BackgroundTransparency=1,
					ZIndex=55
				})

				local function closeSub()
					if not subOpen then return end
					subSeq+=1
					local id=subSeq
					subOpen=false
					ctx.stopDrag()
					ctx.cancelTweens(subTweens)
					tw(subLayer,.18,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In,subTweens)
					tw(subCanvas,.18,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In,subTweens).Completed:Connect(function()
						if id==subSeq and not subOpen and subLayer.Parent then
							subLayer.Visible=false
							for _,c in ipairs(subBody:GetChildren()) do c:Destroy() end
						end
					end)
				end

				subLayer.Activated:Connect(closeSub)
				subClose.Activated:Connect(closeSub)
				subClose.MouseEnter:Connect(function() tw(subClose,.16,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
				subClose.MouseLeave:Connect(function() tw(subClose,.16,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

				local function openSub(title,w,h,build)
					subSeq+=1
					ctx.stopDrag()
					ctx.cancelTweens(subTweens)
					for _,c in ipairs(subBody:GetChildren()) do c:Destroy() end
					subTitle.Text=tr(title)
					subCanvas.Size=UDim2.fromOffset(w+K.PAD*2,h+K.PAD*2)
					subCard.Size=UDim2.fromOffset(w,h)
					subLayer.BackgroundTransparency=1
					subCanvas.GroupTransparency=1
					subLayer.Visible=true
					subOpen=true
					build(subBody)
					tw(subLayer,.22,{BackgroundTransparency=.42},Enum.EasingStyle.Quad,Enum.EasingDirection.Out,subTweens)
					tw(subCanvas,.22,{GroupTransparency=0},Enum.EasingStyle.Quad,Enum.EasingDirection.Out,subTweens)
				end

				local function openColorSub(item)
					openSub(item.label,264,208,function(sb)
						local col=item.color or Color3.fromRGB(215,92,92)
						local h,s,v=col:ToHSV()

						local svWrap=mk("Frame",sb,{Size=UDim2.fromOffset(110,110),Position=UDim2.fromOffset(0,2),BackgroundTransparency=1,ZIndex=56})
						local svBox=mk("TextButton",svWrap,{
							Size=UDim2.fromScale(1,1),
							BackgroundColor3=Color3.fromHSV(h,1,1),
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ClipsDescendants=true,
							ZIndex=56
						})
						round(svBox,55)

						local wl=mk("Frame",svBox,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=57})
						round(wl,55)
						mk("UIGradient",wl,{Transparency=NumberSequence.new(0,1)})

						local bl=mk("Frame",svBox,{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,ZIndex=58})
						round(bl,55)
						mk("UIGradient",bl,{Rotation=90,Transparency=NumberSequence.new(1,0)})

						local svDot=mk("Frame",svWrap,{
							AnchorPoint=Vector2.new(.5,.5),
							Size=UDim2.fromOffset(12,12),
							BackgroundColor3=col,
							BorderSizePixel=0,
							ZIndex=60
						})
						round(svDot,6)
						strokeOf(svDot,Color3.new(1,1,1),1.5)

						local hueBar=mk("TextButton",sb,{
							Size=UDim2.fromOffset(14,110),
							Position=UDim2.fromOffset(122,2),
							BackgroundColor3=Color3.new(1,1,1),
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=56
						})
						round(hueBar,7)
						mk("UIGradient",hueBar,{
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

						local hueKnob=mk("Frame",hueBar,{
							AnchorPoint=Vector2.new(.5,.5),
							Size=UDim2.fromOffset(18,8),
							BackgroundColor3=C.KNOB,
							BorderSizePixel=0,
							ZIndex=58
						})
						round(hueKnob,4)
						strokeOf(hueKnob,Color3.new(0,0,0))

						local function rgbBox(tag,y)
							local f=mk("Frame",sb,{Size=UDim2.fromOffset(96,30),Position=UDim2.fromOffset(148,y),BackgroundColor3=C.BG,BorderSizePixel=0,ZIndex=56})
							round(f,8)
							strokeOf(f,C.STROKE)
							lbl(f,tag,UDim2.fromOffset(22,30),UDim2.fromOffset(8,0),C.SUB,11,Enum.Font.GothamSemibold,nil,57)
							return mk("TextBox",f,{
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
								ZIndex=57
							})
						end

						local rB,gB,bB=rgbBox("R",2),rgbBox("G",42),rgbBox("B",82)

						local prev=mk("Frame",sb,{Size=UDim2.fromOffset(26,26),Position=UDim2.fromOffset(0,124),BackgroundColor3=col,BorderSizePixel=0,ZIndex=56})
						round(prev,13)
						strokeOf(prev,C.STROKE)

						local hexWrap=mk("Frame",sb,{Size=UDim2.fromOffset(210,26),Position=UDim2.fromOffset(34,124),BackgroundColor3=C.BG,BorderSizePixel=0,ZIndex=56})
						round(hexWrap,8)
						strokeOf(hexWrap,C.STROKE)

						local hexBox=mk("TextBox",hexWrap,{
							Size=UDim2.new(1,-16,1,0),
							Position=UDim2.fromOffset(8,0),
							BackgroundTransparency=1,
							BorderSizePixel=0,
							TextColor3=C.TXT,
							TextSize=12,
							Font=Enum.Font.GothamMedium,
							ClearTextOnFocus=false,
							ZIndex=57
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
							item.color=col
							if activeSyncs[item] then activeSyncs[item]() end
							if fire and item.onColor then item.onColor(col) end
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
					end)
				end

				local function openDropSub(title,optsList,multi,chosenMap,curSel,onPick)
					openSub(title,244,236,function(sb)
						local dSearchWrap=mk("Frame",sb,{
							Size=UDim2.new(1,0,0,28),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							ZIndex=56
						})
						round(dSearchWrap,8)
						strokeOf(dSearchWrap,C.STROKE)

						mk("ImageLabel",dSearchWrap,{
							AnchorPoint=Vector2.new(0,.5),
							Position=UDim2.new(0,8,.5,0),
							Size=UDim2.fromOffset(11,11),
							BackgroundTransparency=1,
							Image=K.SEARCH,
							ImageColor3=C.SUB,
							ScaleType=Enum.ScaleType.Fit,
							ZIndex=57
						})

						local dSearch=mk("TextBox",dSearchWrap,{
							Size=UDim2.new(1,-30,1,0),
							Position=UDim2.fromOffset(24,0),
							BackgroundTransparency=1,
							BorderSizePixel=0,
							Text="",
							PlaceholderText=tr("Search..."),
							PlaceholderColor3=Color3.fromRGB(102,102,110),
							TextColor3=C.TXT,
							TextSize=11,
							Font=Enum.Font.GothamMedium,
							TextXAlignment=Enum.TextXAlignment.Left,
							ClearTextOnFocus=false,
							ZIndex=57
						})

						local sc=mk("ScrollingFrame",sb,{
							Size=UDim2.new(1,0,0,142),
							Position=UDim2.fromOffset(0,36),
							BackgroundTransparency=1,
							BorderSizePixel=0,
							ScrollBarThickness=0,
							AutomaticCanvasSize=Enum.AutomaticSize.Y,
							CanvasSize=UDim2.new(),
							ScrollingDirection=Enum.ScrollingDirection.Y,
							ScrollingEnabled=#optsList>4,
							ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
							ZIndex=56
						})
						mk("UIListLayout",sc,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
						local updateFade=addScrollFade(sc,Color3.fromRGB(13,13,15),59,12)

						local dEmpty=lbl(sb,":(",UDim2.new(1,0,0,142),UDim2.fromOffset(0,36),C.SUB,28,Enum.Font.GothamBold,Enum.TextXAlignment.Center,56)
						dEmpty.Visible=#optsList==0

						local rows={}
						for idx,opt in ipairs(optsList) do
							local ok=rawKey(opt)
							local on=multi and chosenMap[ok]==true or ok==curSel
							local item=mk("TextButton",sc,{
								LayoutOrder=idx,
								Size=UDim2.new(1,0,0,28),
								BackgroundTransparency=1,
								BorderSizePixel=0,
								Text=tr(opt),
								TextColor3=on and Color3.fromRGB(240,240,245) or C.SUB,
								TextSize=12,
								Font=Enum.Font.GothamMedium,
								TextXAlignment=Enum.TextXAlignment.Left,
								TextTruncate=Enum.TextTruncate.AtEnd,
								AutoButtonColor=false,
								ZIndex=57
							})
							mk("UIPadding",item,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
							item.Activated:Connect(function()
								if multi then
									chosenMap[ok]=not chosenMap[ok]
									tw(item,.15,{TextColor3=chosenMap[ok] and Color3.fromRGB(240,240,245) or C.SUB},Enum.EasingStyle.Quad)
									onPick(getSelectedList(optsList,chosenMap))
								else
									onPick(ok)
									closeSub()
								end
							end)
							table.insert(rows,{item=item,opt=opt})
						end

						dSearch:GetPropertyChangedSignal("Text"):Connect(function()
							local q=lowerU(dSearch.Text:gsub("^%s+",""):gsub("%s+$",""))
							local vis=0
							for _,r in ipairs(rows) do
								local show=q=="" or matchQuery(r.opt,q)
								r.item.Visible=show
								if show then vis+=1 end
							end
							sc.ScrollingEnabled=vis>4
							sc.CanvasPosition=Vector2.new(0,0)
							dEmpty.Visible=vis==0
							task.defer(updateFade)
						end)
					end)
				end

				lbl(body,tr(leftTitle),UDim2.new(.54,-4,0,14),UDim2.fromOffset(2,0),C.SUB,10,Enum.Font.GothamSemibold,nil,45)
				lbl(body,tr(rightTitle),UDim2.new(.46,-6,0,14),UDim2.new(.54,8,0,0),C.SUB,10,Enum.Font.GothamSemibold,nil,45)

				mk("Frame",body,{
					Size=UDim2.new(0,1,1,0),
					Position=UDim2.new(.54,1,0,0),
					BackgroundColor3=Color3.fromRGB(30,30,34),
					BorderSizePixel=0,
					ZIndex=44
				})

				local leftSc=mk("ScrollingFrame",body,{
					Position=UDim2.fromOffset(-1,18),
					Size=UDim2.new(.54,-3,1,-18),
					BackgroundTransparency=1,
					BorderSizePixel=0,
					ScrollBarThickness=0,
					AutomaticCanvasSize=Enum.AutomaticSize.Y,
					CanvasSize=UDim2.new(),
					ScrollingDirection=Enum.ScrollingDirection.Y,
					ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
					ZIndex=44
				})
				mk("UIPadding",leftSc,{PaddingTop=UDim.new(0,1),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,1),PaddingRight=UDim.new(0,1)})
				mk("UIListLayout",leftSc,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})
				addScrollFade(leftSc,Color3.fromRGB(13,13,15),48,10)

				local rightSc=mk("ScrollingFrame",body,{
					Position=UDim2.new(.54,6,0,18),
					Size=UDim2.new(.46,-5,1,-18),
					BackgroundTransparency=1,
					BorderSizePixel=0,
					ScrollBarThickness=0,
					AutomaticCanvasSize=Enum.AutomaticSize.Y,
					CanvasSize=UDim2.new(),
					ScrollingDirection=Enum.ScrollingDirection.Y,
					ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
					ZIndex=44
				})
				mk("UIPadding",rightSc,{PaddingTop=UDim.new(0,1),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,1),PaddingRight=UDim.new(0,1)})
				mk("UIListLayout",rightSc,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})
				addScrollFade(rightSc,Color3.fromRGB(13,13,15),48,10)

				for idx,item in ipairs(leftItems) do
					local row=mk("Frame",leftSc,{
						LayoutOrder=idx,
						Size=UDim2.new(1,0,0,K.EL_H),
						BackgroundColor3=C.BG,
						BorderSizePixel=0,
						ZIndex=45
					})
					round(row,10)
					strokeOf(row,C.STROKE)

					local rightPad=50
					local swatchBtn

					local tBtn=mk("TextButton",row,{
						AnchorPoint=Vector2.new(1,.5),
						Position=UDim2.new(1,-10,.5,0),
						Size=UDim2.fromOffset(36,20),
						BackgroundColor3=item.state and C.ON or C.OFF,
						BorderSizePixel=0,
						Text="",
						AutoButtonColor=false,
						ZIndex=46
					})
					round(tBtn,10)

					local knob=mk("Frame",tBtn,{
						AnchorPoint=Vector2.new(0,.5),
						Position=item.state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0),
						Size=UDim2.fromOffset(16,16),
						BackgroundColor3=C.KNOB,
						BorderSizePixel=0,
						ZIndex=47
					})
					round(knob,8)

					if item.options then
						local editBtn=mk("TextButton",row,{
							AnchorPoint=Vector2.new(1,.5),
							Position=UDim2.new(1,-rightPad,.5,0),
							Size=UDim2.fromOffset(20,20),
							BackgroundTransparency=1,
							Text="",
							AutoButtonColor=false,
							ZIndex=46
						})
						local editIcon=mk("ImageLabel",editBtn,{
							AnchorPoint=Vector2.new(.5,.5),
							Position=UDim2.fromScale(.5,.5),
							Size=UDim2.fromOffset(11,11),
							BackgroundTransparency=1,
							Image=K.PENCIL,
							ImageColor3=C.SUB,
							ScaleType=Enum.ScaleType.Fit,
							ZIndex=47
						})
						editBtn.MouseEnter:Connect(function() tw(editIcon,.14,{ImageColor3=C.TXT},Enum.EasingStyle.Quad) end)
						editBtn.MouseLeave:Connect(function() tw(editIcon,.14,{ImageColor3=C.SUB},Enum.EasingStyle.Quad) end)
						editBtn.Activated:Connect(function()
							openDropSub(item.label,item.options,true,item.chosen,nil,function(selected)
								if item.onOptions then item.onOptions(selected) end
							end)
						end)
						rightPad+=24
					end

					if item.color then
						swatchBtn=mk("TextButton",row,{
							AnchorPoint=Vector2.new(1,.5),
							Position=UDim2.new(1,-rightPad,.5,0),
							Size=UDim2.fromOffset(16,16),
							BackgroundColor3=item.color,
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=46
						})
						round(swatchBtn,8)
						swatchBtn.Activated:Connect(function()
							openColorSub(item)
						end)
						rightPad+=22
					end

					lbl(row,tr(item.label),UDim2.new(1,-(rightPad+12),1,0),UDim2.fromOffset(10,0),C.TXT,12,Enum.Font.GothamMedium,nil,46)

					local function sync()
						if not row.Parent then return end
						tw(tBtn,.2,{BackgroundColor3=item.state and C.ON or C.OFF})
						tw(knob,.2,{Position=item.state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0)})
						if swatchBtn and item.color then
							swatchBtn.BackgroundColor3=item.color
						end
					end
					activeSyncs[item]=sync

					tBtn.Activated:Connect(function()
						item.state=not item.state
						sync()
						if item.bindable then ctx.syncBindState(item.flag) end
						if item.onToggle then item.onToggle(item.state) end
					end)
				end

				for idx,item in ipairs(rightItems) do
					if item.kind=="dropdown" then
						local function getList() return type(item.list)=="function" and item.list() or item.list end
						local function sum()
							if not item.multi then return displayForOpt(getList(),item.sel) end
							local out={}
							for _,o in ipairs(getList()) do
								if item.chosen[rawKey(o)] then table.insert(out,tr(o)) end
							end
							return #out>0 and table.concat(out,", ") or tr("None")
						end

						local btn=mk("TextButton",rightSc,{
							LayoutOrder=idx,
							Size=UDim2.new(1,0,0,K.EL_H),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=45
						})
						round(btn,10)
						strokeOf(btn,C.STROKE)
						hoverBg(btn,C.BG,C.HOV)

						lbl(btn,tr(item.label),UDim2.new(.55,-10,1,0),UDim2.fromOffset(10,0),C.TXT,12,Enum.Font.GothamMedium,nil,46)
						local vL=lbl(btn,sum(),UDim2.new(.45,-20,1,0),UDim2.new(.55,0,0,0),C.SUB,11,Enum.Font.GothamMedium,Enum.TextXAlignment.Right,46)
						lbl(btn,"›",UDim2.fromOffset(16,20),UDim2.new(1,-20,.5,-10),C.SUB,17,Enum.Font.GothamBold,Enum.TextXAlignment.Center,46)

						activeSyncs[item]=function()
							if vL.Parent then vL.Text=sum() end
						end

						btn.Activated:Connect(function()
							openDropSub(item.label,getList(),item.multi,item.chosen,item.sel,function(res)
								if not item.multi then item.sel=res end
								vL.Text=sum()
								if item.cb then item.cb(res) end
							end)
						end)

					elseif item.kind=="slider" then
						local box=mk("Frame",rightSc,{
							LayoutOrder=idx,
							Size=UDim2.new(1,0,0,K.EL_H),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							ZIndex=45
						})
						round(box,10)
						strokeOf(box,C.STROKE)

						lbl(box,tr(item.label),UDim2.new(1,-56,0,14),UDim2.fromOffset(10,3),C.TXT,11,Enum.Font.GothamMedium,nil,46)
						local valBox=mk("TextBox",box,{
							Size=UDim2.fromOffset(38,14),
							Position=UDim2.new(1,-46,0,3),
							BackgroundColor3=Color3.fromRGB(27,27,32),
							BorderSizePixel=0,
							Text=tostring(item.val),
							TextColor3=Color3.fromRGB(205,205,212),
							TextSize=10,
							Font=Enum.Font.GothamMedium,
							ClearTextOnFocus=false,
							ZIndex=47
						})
						round(valBox,4)

						local hit=mk("TextButton",box,{
							Size=UDim2.new(1,-16,0,16),
							Position=UDim2.fromOffset(8,17),
							BackgroundTransparency=1,
							Text="",
							AutoButtonColor=false,
							ZIndex=47
						})
						local track=mk("Frame",hit,{
							AnchorPoint=Vector2.new(0,.5),
							Position=UDim2.fromScale(0,.5),
							Size=UDim2.new(1,0,0,4),
							BackgroundColor3=C.TRACK,
							BorderSizePixel=0,
							ZIndex=46
						})
						round(track,2)
						local p0=(item.val-item.min)/math.max(1,item.max-item.min)
						local fill=mk("Frame",track,{Size=UDim2.fromScale(p0,1),BackgroundColor3=C.FILL,BorderSizePixel=0,ZIndex=47})
						round(fill,2)
						local knob=mk("Frame",track,{
							AnchorPoint=Vector2.new(.5,.5),
							Position=UDim2.fromScale(p0,.5),
							Size=UDim2.fromOffset(10,10),
							BackgroundColor3=C.KNOB,
							BorderSizePixel=0,
							ZIndex=48
						})
						round(knob,5)

						local function sync()
							if not box.Parent then return end
							local p=(item.val-item.min)/math.max(1,item.max-item.min)
							valBox.Text=tostring(item.val)
							fill.Size=UDim2.fromScale(p,1)
							knob.Position=UDim2.fromScale(p,.5)
						end
						activeSyncs[item]=sync

						local function set(n)
							item.val=math.clamp(math.floor(n+.5),item.min,item.max)
							sync()
							if item.cb then item.cb(item.val) end
						end

						valBox.FocusLost:Connect(function()
							local n=tonumber(valBox.Text)
							if n then set(n) else valBox.Text=tostring(item.val) end
						end)
						ctx.bindDrag(hit,function(pos)
							local rel=math.clamp((pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
							set(item.min+(item.max-item.min)*rel)
						end)

					elseif item.kind=="toggle" then
						local row=mk("TextButton",rightSc,{
							LayoutOrder=idx,
							Size=UDim2.new(1,0,0,K.EL_H),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=45
						})
						round(row,10)
						strokeOf(row,C.STROKE)
						lbl(row,tr(item.label),UDim2.new(1,-56,1,0),UDim2.fromOffset(10,0),C.TXT,12,Enum.Font.GothamMedium,nil,46)

						local tTrack=mk("Frame",row,{
							AnchorPoint=Vector2.new(1,.5),
							Position=UDim2.new(1,-10,.5,0),
							Size=UDim2.fromOffset(36,20),
							BackgroundColor3=item.state and C.ON or C.OFF,
							BorderSizePixel=0,
							ZIndex=46
						})
						round(tTrack,10)
						local tKnob=mk("Frame",tTrack,{
							AnchorPoint=Vector2.new(0,.5),
							Position=item.state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0),
							Size=UDim2.fromOffset(16,16),
							BackgroundColor3=C.KNOB,
							BorderSizePixel=0,
							ZIndex=47
						})
						round(tKnob,8)

						local function sync()
							if not row.Parent then return end
							tw(tTrack,.2,{BackgroundColor3=item.state and C.ON or C.OFF})
							tw(tKnob,.2,{Position=item.state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0)})
						end
						activeSyncs[item]=sync

						row.Activated:Connect(function()
							item.state=not item.state
							sync()
							if item.bindable then ctx.syncBindState(item.flag) end
							if item.cb then item.cb(item.state) end
						end)

					elseif item.kind=="color" then
						local row=mk("TextButton",rightSc,{
							LayoutOrder=idx,
							Size=UDim2.new(1,0,0,K.EL_H),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=45
						})
						round(row,10)
						strokeOf(row,C.STROKE)
						hoverBg(row,C.BG,C.HOV)
						lbl(row,tr(item.label),UDim2.new(1,-46,1,0),UDim2.fromOffset(10,0),C.TXT,12,Enum.Font.GothamMedium,nil,46)

						local sw=mk("Frame",row,{
							AnchorPoint=Vector2.new(1,.5),
							Position=UDim2.new(1,-10,.5,0),
							Size=UDim2.fromOffset(18,18),
							BackgroundColor3=item.color,
							BorderSizePixel=0,
							ZIndex=46
						})
						round(sw,9)

						activeSyncs[item]=function()
							if sw.Parent then sw.BackgroundColor3=item.color end
						end
						row.Activated:Connect(function()
							openColorSub(item)
						end)

					elseif item.kind=="button" then
						local btn=mk("TextButton",rightSc,{
							LayoutOrder=idx,
							Size=UDim2.new(1,0,0,K.EL_H),
							BackgroundColor3=C.BG,
							BorderSizePixel=0,
							Text="",
							AutoButtonColor=false,
							ZIndex=45
						})
						round(btn,10)
						strokeOf(btn,C.STROKE)
						attachButtonSheen(btn,10)
						lbl(btn,tr(item.label),UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),C.TXT,12,Enum.Font.GothamMedium,Enum.TextXAlignment.Center,47)
						btn.Activated:Connect(function()
							tw(btn,.08,{BackgroundColor3=Color3.fromRGB(36,36,42)},Enum.EasingStyle.Quad)
							task.delay(.11,function()
								if btn.Parent then tw(btn,.18,{BackgroundColor3=C.BG},Enum.EasingStyle.Quad) end
							end)
							if item.cb then item.cb() end
						end)
					end
				end
			end,true,function()
				table.clear(activeSyncs)
				local sl=ctx.popupCard:FindFirstChild("EspSubLayer")
				if sl then sl:Destroy() end
			end)
		end

		return api
	end
end
