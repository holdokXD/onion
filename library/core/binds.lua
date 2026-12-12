return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,attachButtonSheen,addScrollFade=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.attachButtonSheen,ctx.addScrollFade
	local K,C,UIS=ctx.K,ctx.C,ctx.S.UIS
	local tr,lowerU,matchQuery=ctx.tr,ctx.lowerU,ctx.matchQuery

	ctx.bindsCfg={enabled=false,editing=false,size=52,opacity=15,listening=nil}
	local bindsCfg=ctx.bindsCfg

	local bindHolder=mk("Frame",ctx.gui,{
		Name="BindsOverlay",
		Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,
		Visible=false,
		ZIndex=15
	})
	ctx.bindHolder=bindHolder

	local function shortKey(k)
		if not k or k=="" then return tr("None") end
		local map={RightShift="RShift",LeftShift="LShift",RightControl="RCtrl",LeftControl="LCtrl",RightAlt="RAlt",LeftAlt="LAlt",Return="Enter",Space="Space"}
		return map[k] or k
	end

	local function isBindTextHidden(it)
		local st=ctx.bindState[it.id]
		return st and type(st.label)=="string" and st.label~="" and not st.label:match("%S")
	end

	local function bindDisplayName(it)
		local st=ctx.bindState[it.id]
		if st and type(st.label)=="string" and st.label:match("%S") then return st.label end
		return tr(it.name)
	end

	local function bindBtnText(it)
		if isBindTextHidden(it) then return "" end
		return bindDisplayName(it)
	end

	local function defaultBindPos(idx)
		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
		local s=bindsCfg.size
		local gap=10
		local col=(idx-1)%3
		local row=math.floor((idx-1)/3)
		return 16+col*(s+gap),math.max(52,vp.Y-s-20-row*(s+gap))
	end

	function ctx.hitBindBtn(pos)
		if not bindsCfg.enabled or not bindsCfg.editing then return false end
		for _,b in pairs(ctx.bindBtns) do
			if b.btn.Parent and b.btn.Visible then
				local p,s=b.btn.AbsolutePosition,b.btn.AbsoluteSize
				if pos.X>=p.X and pos.X<=p.X+s.X and pos.Y>=p.Y and pos.Y<=p.Y+s.Y then
					return true
				end
			end
		end
		return false
	end

	local function styleBindBtn(it)
		local b=ctx.bindBtns[it.id]
		if not b or not b.btn.Parent then return end
		local st=ctx.bindState[it.id]
		local on=it.getState and it.getState()==true
		local s=bindsCfg.size
		local t=math.clamp(bindsCfg.opacity/100,0,1)
		b.btn.Size=UDim2.fromOffset(s,s)
		b.btn.BackgroundTransparency=t
		b.nameL.Text=bindBtnText(it)
		b.nameL.TextSize=math.clamp(math.floor(s*.2),8,14)
		b.nameL.TextTransparency=t
		b.keyL.Text=st.key and shortKey(st.key) or ""
		b.keyL.Visible=st.key~=nil and st.key~=""
		b.keyL.TextTransparency=t
		if it.kind=="slider" and it.getVal then
			b.subL.Text=tostring(it.getVal())
			b.subL.Visible=true
			b.subL.TextTransparency=t
		else
			b.subL.Visible=false
		end
		local col
		if it.kind=="toggle" then
			col=on and C.ON or (bindsCfg.editing and Color3.fromRGB(190,190,198) or Color3.fromRGB(72,72,78))
		elseif it.kind=="color" and it.getColor then
			col=it.getColor()
		else
			col=bindsCfg.editing and Color3.fromRGB(190,190,198) or Color3.fromRGB(72,72,78)
		end
		b.stroke.Color=col
		b.stroke.Transparency=math.clamp(.15+t*.85,0,1)
	end

	local function flashBindBtn(id)
		local b=ctx.bindBtns[id]
		if not b or not b.btn.Parent or bindsCfg.opacity>=100 then return end
		tw(b.btn,.07,{BackgroundColor3=Color3.fromRGB(36,36,42)},Enum.EasingStyle.Quad)
		task.delay(.11,function()
			if b.btn.Parent then tw(b.btn,.16,{BackgroundColor3=Color3.new(0,0,0)},Enum.EasingStyle.Quad) end
		end)
	end

	local function syncBindBtn(it)
		local st=ctx.bindState[it.id]
		if not st then return end
		local want=bindsCfg.enabled and st.show
		local existing=ctx.bindBtns[it.id]
		if not want then
			if existing then
				existing.btn:Destroy()
				ctx.bindBtns[it.id]=nil
			end
			return
		end
		if not existing then
			if not st.x or not st.y then
				local idx=1
				for _ in pairs(ctx.bindBtns) do idx+=1 end
				st.x,st.y=defaultBindPos(idx)
			end
			local btn=mk("TextButton",bindHolder,{
				Position=UDim2.fromOffset(st.x,st.y),
				BackgroundColor3=Color3.new(0,0,0),
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=16
			})
			mk("UICorner",btn,{CornerRadius=UDim.new(.5,0)})
			local bStroke=strokeOf(btn,Color3.fromRGB(72,72,78),1.5,.15)
			local nameL=mk("TextLabel",btn,{
				BackgroundTransparency=1,
				Size=UDim2.new(1,-10,0,28),
				Position=UDim2.new(0,5,.5,-14),
				Text=bindBtnText(it),
				TextColor3=C.TXT,
				TextSize=10,
				Font=Enum.Font.GothamMedium,
				TextWrapped=true,
				TextTruncate=Enum.TextTruncate.AtEnd,
				TextXAlignment=Enum.TextXAlignment.Center,
				TextYAlignment=Enum.TextYAlignment.Center,
				ZIndex=17
			})
			local keyL=lbl(btn,"",UDim2.new(1,-8,0,10),UDim2.fromOffset(4,4),C.SUB,8,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,17)
			local subL=lbl(btn,"",UDim2.new(1,-8,0,10),UDim2.new(0,4,1,-14),Color3.fromRGB(165,165,172),8,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,17)

			btn.InputBegan:Connect(function(i)
				if not bindsCfg.editing then return end
				if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
				local startMouse=i.Position
				local startPos=btn.Position
				ctx.startDrag(i,function(pos)
					if not btn.Parent or not bindsCfg.editing then ctx.stopDrag() return end
					local d=pos-startMouse
					local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
					local nx=math.clamp(math.floor(startPos.X.Offset+d.X+.5),4,math.max(4,vp.X-btn.AbsoluteSize.X-4))
					local ny=math.clamp(math.floor(startPos.Y.Offset+d.Y+.5),4,math.max(4,vp.Y-btn.AbsoluteSize.Y-4))
					btn.Position=UDim2.fromOffset(nx,ny)
					st.x,st.y=nx,ny
				end)
			end)
			btn.Activated:Connect(function()
				if bindsCfg.editing then return end
				flashBindBtn(it.id)
				it.trigger()
			end)

			ctx.bindBtns[it.id]={btn=btn,stroke=bStroke,nameL=nameL,keyL=keyL,subL=subL}
		else
			if st.x and st.y then
				existing.btn.Position=UDim2.fromOffset(st.x,st.y)
			end
		end
		styleBindBtn(it)
	end

	function ctx.refreshAllBinds()
		bindHolder.Visible=bindsCfg.enabled
		for _,it in ipairs(ctx.bindReg) do
			syncBindBtn(it)
		end
	end

	function ctx.regBind(id,name,kind,trigger,opts)
		opts=opts or {}
		local key=ctx.rawKey(id)
		ctx.bindState[key]=ctx.bindState[key] or {show=false,key=opts.defKey}
		local entry={id=key,name=name,kind=kind,trigger=trigger,getState=opts.getState,getVal=opts.getVal,getColor=opts.getColor}
		table.insert(ctx.bindReg,entry)
		return entry
	end

	function ctx.syncBindState(id)
		local key=ctx.rawKey(id)
		for _,it in ipairs(ctx.bindReg) do
			if it.id==key then
				styleBindBtn(it)
				break
			end
		end
	end

	function ctx.cancelListening()
		if not bindsCfg.listening then return end
		local l=bindsCfg.listening
		bindsCfg.listening=nil
		if l.btn and l.btn.Parent then
			local st=ctx.bindState[l.it.id]
			l.btn.Text=shortKey(st.key)
			l.btn.TextColor3=st.key and C.TXT or C.SUB
		end
	end

	ctx.regConn(UIS.InputBegan:Connect(function(i,gp)
		if bindsCfg.listening then
			if i.UserInputType==Enum.UserInputType.Keyboard then
				local l=bindsCfg.listening
				bindsCfg.listening=nil
				local st=ctx.bindState[l.it.id]
				if i.KeyCode==Enum.KeyCode.Escape or i.KeyCode==Enum.KeyCode.Backspace then
					st.key=nil
				else
					st.key=i.KeyCode.Name
				end
				if l.btn.Parent then
					l.btn.Text=shortKey(st.key)
					l.btn.TextColor3=st.key and C.TXT or C.SUB
				end
				syncBindBtn(l.it)
			end
			return
		end
		if gp or not bindsCfg.enabled or bindsCfg.editing then return end
		if i.UserInputType==Enum.UserInputType.Keyboard then
			local k=i.KeyCode.Name
			for _,it in ipairs(ctx.bindReg) do
				local st=ctx.bindState[it.id]
				if st and st.key==k then
					flashBindBtn(it.id)
					it.trigger()
				end
			end
		end
	end))

	local function makePopupMiniSlider(parent,text,min,max,val,onChange)
		local box=mk("Frame",parent,{
			Size=UDim2.new(1,0,0,32),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=44
		})
		round(box,9)
		strokeOf(box,C.STROKE)
		lbl(box,tr(text),UDim2.new(1,-44,0,14),UDim2.fromOffset(8,2),C.TXT,10,Enum.Font.GothamMedium,nil,45)
		local valBox=mk("TextBox",box,{
			Size=UDim2.fromOffset(34,13),
			Position=UDim2.new(1,-40,0,2),
			BackgroundColor3=Color3.fromRGB(27,27,32),
			BorderSizePixel=0,
			Text=tostring(val),
			TextColor3=Color3.fromRGB(205,205,212),
			TextSize=9,
			Font=Enum.Font.GothamMedium,
			ClearTextOnFocus=false,
			ZIndex=46
		})
		round(valBox,4)

		local hit=mk("TextButton",box,{
			Size=UDim2.new(1,-16,0,15),
			Position=UDim2.fromOffset(8,16),
			BackgroundTransparency=1,
			Text="",
			AutoButtonColor=false,
			ZIndex=46
		})
		local track=mk("Frame",hit,{
			AnchorPoint=Vector2.new(0,.5),
			Position=UDim2.fromScale(0,.5),
			Size=UDim2.new(1,0,0,4),
			BackgroundColor3=C.TRACK,
			BorderSizePixel=0,
			ZIndex=45
		})
		round(track,2)
		local p0=(val-min)/math.max(1,max-min)
		local fill=mk("Frame",track,{Size=UDim2.fromScale(p0,1),BackgroundColor3=C.FILL,BorderSizePixel=0,ZIndex=46})
		round(fill,2)
		local knob=mk("Frame",track,{
			AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(p0,.5),
			Size=UDim2.fromOffset(9,9),
			BackgroundColor3=C.KNOB,
			BorderSizePixel=0,
			ZIndex=47
		})
		round(knob,5)

		local cur=val
		local function set(n)
			cur=math.clamp(math.floor(n+.5),min,max)
			local p=(cur-min)/math.max(1,max-min)
			valBox.Text=tostring(cur)
			fill.Size=UDim2.fromScale(p,1)
			knob.Position=UDim2.fromScale(p,.5)
			onChange(cur)
		end

		valBox.FocusLost:Connect(function()
			local n=tonumber(valBox.Text)
			if n then set(n) else valBox.Text=tostring(cur) end
		end)

		ctx.bindDrag(hit,function(pos)
			local rel=math.clamp((pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1)
			set(min+(max-min)*rel)
		end)
		return box
	end

	function ctx.openBindsPopup()
		bindsCfg.editing=true
		ctx.refreshAllBinds()
		ctx.openPopup("Binds",308,268,function(body)
			local sBox=makePopupMiniSlider(body,"Size",36,100,bindsCfg.size,function(v)
				bindsCfg.size=v
				ctx.refreshAllBinds()
			end)
			sBox.Size=UDim2.new(.5,-3,0,32)
			sBox.Position=UDim2.fromOffset(0,0)

			local oBox=makePopupMiniSlider(body,"Opacity",0,100,bindsCfg.opacity,function(v)
				bindsCfg.opacity=v
				ctx.refreshAllBinds()
			end)
			oBox.Size=UDim2.new(.5,-3,0,32)
			oBox.Position=UDim2.new(.5,3,0,0)

			local dSearchWrap=mk("Frame",body,{
				Size=UDim2.new(1,-68,0,28),
				Position=UDim2.fromOffset(0,38),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=44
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
				ZIndex=45
			})

			local bSearch=mk("TextBox",dSearchWrap,{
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
				ZIndex=45
			})
			bSearch.Focused:Connect(ctx.cancelListening)

			local rstBtn=mk("TextButton",body,{
				Size=UDim2.fromOffset(62,28),
				Position=UDim2.new(1,-62,0,38),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=44
			})
			round(rstBtn,8)
			strokeOf(rstBtn,C.STROKE)
			attachButtonSheen(rstBtn,8)
			lbl(rstBtn,tr("Reset"),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamMedium,Enum.TextXAlignment.Center,46)
			rstBtn.Activated:Connect(function()
				local idx=0
				for _,it in ipairs(ctx.bindReg) do
					local st=ctx.bindState[it.id]
					if st and st.show then
						idx+=1
						st.x,st.y=defaultBindPos(idx)
					elseif st then
						st.x,st.y=nil,nil
					end
				end
				ctx.refreshAllBinds()
				ctx.notify("Positions reset",2)
			end)

			local sc=mk("ScrollingFrame",body,{
				Size=UDim2.new(1,2,1,-74),
				Position=UDim2.fromOffset(-1,72),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				ScrollBarThickness=0,
				AutomaticCanvasSize=Enum.AutomaticSize.Y,
				CanvasSize=UDim2.new(),
				ScrollingDirection=Enum.ScrollingDirection.Y,
				ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
				ZIndex=44
			})
			mk("UIPadding",sc,{PaddingTop=UDim.new(0,1),PaddingBottom=UDim.new(0,2),PaddingLeft=UDim.new(0,1),PaddingRight=UDim.new(0,1)})
			mk("UIListLayout",sc,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
			local updateFade=addScrollFade(sc,Color3.fromRGB(13,13,15),48,11)

			local bEmpty=lbl(body,":(",UDim2.new(1,0,1,-74),UDim2.fromOffset(0,72),C.SUB,28,Enum.Font.GothamBold,Enum.TextXAlignment.Center,44)
			bEmpty.Visible=false

			local renameLayer=mk("TextButton",ctx.popupCard,{
				Name="RenameLayer",
				Size=UDim2.fromScale(1,1),
				BackgroundColor3=Color3.new(0,0,0),
				BackgroundTransparency=.42,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				Visible=false,
				ZIndex=52
			})
			round(renameLayer,18)

			local rCard=mk("Frame",renameLayer,{
				AnchorPoint=Vector2.new(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.new(1,-40,0,90),
				BackgroundColor3=Color3.fromRGB(16,16,19),
				BorderSizePixel=0,
				Active=true,
				ZIndex=54
			})
			round(rCard,14)
			addSoftGlow(rCard,14,true)

			local rBoxWrap=mk("Frame",rCard,{
				Size=UDim2.new(1,-20,0,30),
				Position=UDim2.fromOffset(10,11),
				BackgroundColor3=Color3.fromRGB(23,23,27),
				BorderSizePixel=0,
				ZIndex=55
			})
			round(rBoxWrap,8)
			strokeOf(rBoxWrap,Color3.fromRGB(44,44,50))

			local rBox=mk("TextBox",rBoxWrap,{
				Size=UDim2.new(1,-16,1,0),
				Position=UDim2.fromOffset(8,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text="",
				PlaceholderColor3=Color3.fromRGB(102,102,110),
				TextColor3=C.TXT,
				TextSize=12,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Left,
				ClearTextOnFocus=false,
				ZIndex=56
			})

			local rSave=mk("TextButton",rCard,{
				Size=UDim2.new(1,-20,0,28),
				Position=UDim2.fromOffset(10,50),
				BackgroundColor3=Color3.fromRGB(30,30,36),
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=55
			})
			round(rSave,8)
			strokeOf(rSave,Color3.fromRGB(50,50,56))
			attachButtonSheen(rSave,8)
			lbl(rSave,tr("Save"),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,57)

			local renameTarget=nil
			local filterRows

			local function commitRename(val)
				if not renameTarget then return end
				local it,syncRow=renameTarget.it,renameTarget.sync
				local st=ctx.bindState[it.id]
				local raw=tostring(val or "")
				if raw=="" then
					st.label=nil
				elseif not raw:match("%S") then
					st.label=" "
				else
					st.label=raw:gsub("^%s+",""):gsub("%s+$","")
				end
				renameTarget=nil
				renameLayer.Visible=false
				rBox:ReleaseFocus()
				syncRow()
				styleBindBtn(it)
				if filterRows then filterRows(true) end
			end

			renameLayer.Activated:Connect(function()
				renameTarget=nil
				renameLayer.Visible=false
				rBox:ReleaseFocus()
			end)
			rSave.Activated:Connect(function() commitRename(rBox.Text) end)
			rBox.FocusLost:Connect(function(enter)
				if enter then commitRename(rBox.Text) end
			end)

			local rows={}
			for idx,it in ipairs(ctx.bindReg) do
				local st=ctx.bindState[it.id]
				local row=mk("Frame",sc,{
					LayoutOrder=idx,
					Size=UDim2.new(1,0,0,32),
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					ZIndex=45
				})
				round(row,9)
				strokeOf(row,C.STROKE)

				local rl=lbl(row,bindDisplayName(it),UDim2.new(1,-132,1,0),UDim2.fromOffset(9,0),isBindTextHidden(it) and C.DIM or C.TXT,11,Enum.Font.GothamMedium,nil,46)

				local editBtn=mk("TextButton",row,{
					AnchorPoint=Vector2.new(1,.5),
					Position=UDim2.new(1,-98,.5,0),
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

				local keyBtn=mk("TextButton",row,{
					AnchorPoint=Vector2.new(1,.5),
					Position=UDim2.new(1,-46,.5,0),
					Size=UDim2.fromOffset(48,20),
					BackgroundColor3=Color3.fromRGB(27,27,32),
					BorderSizePixel=0,
					Text=shortKey(st.key),
					TextColor3=st.key and C.TXT or C.SUB,
					TextSize=9,
					Font=Enum.Font.GothamMedium,
					TextTruncate=Enum.TextTruncate.AtEnd,
					AutoButtonColor=false,
					ZIndex=46
				})
				round(keyBtn,6)
				strokeOf(keyBtn,Color3.fromRGB(46,46,52))

				keyBtn.Activated:Connect(function()
					ctx.cancelListening()
					bindsCfg.listening={it=it,btn=keyBtn}
					keyBtn.Text="..."
					keyBtn.TextColor3=C.ON
				end)

				local tBtn=mk("TextButton",row,{
					AnchorPoint=Vector2.new(1,.5),
					Position=UDim2.new(1,-8,.5,0),
					Size=UDim2.fromOffset(32,18),
					BackgroundColor3=st.show and C.ON or C.OFF,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=46
				})
				round(tBtn,9)

				local knob=mk("Frame",tBtn,{
					AnchorPoint=Vector2.new(0,.5),
					Position=st.show and UDim2.new(0,16,.5,0) or UDim2.new(0,2,.5,0),
					Size=UDim2.fromOffset(14,14),
					BackgroundColor3=C.KNOB,
					BorderSizePixel=0,
					ZIndex=47
				})
				round(knob,7)

				local function syncRowUI()
					local s=ctx.bindState[it.id]
					rl.Text=bindDisplayName(it)
					rl.TextColor3=isBindTextHidden(it) and C.DIM or C.TXT
					keyBtn.Text=shortKey(s.key)
					keyBtn.TextColor3=s.key and C.TXT or C.SUB
					tw(tBtn,.2,{BackgroundColor3=s.show and C.ON or C.OFF})
					tw(knob,.2,{Position=s.show and UDim2.new(0,16,.5,0) or UDim2.new(0,2,.5,0)})
				end

				editBtn.Activated:Connect(function()
					ctx.cancelListening()
					renameTarget={it=it,sync=syncRowUI}
					rBox.PlaceholderText=tr(it.name)
					rBox.Text=ctx.bindState[it.id].label or ""
					renameLayer.Visible=true
					task.defer(function()
						if rBox.Parent and renameLayer.Visible then rBox:CaptureFocus() end
					end)
				end)

				tBtn.Activated:Connect(function()
					st.show=not st.show
					if st.show and not bindsCfg.enabled and ctx.setEnableBinds then
						ctx.setEnableBinds(true,true)
					end
					syncRowUI()
					syncBindBtn(it)
				end)

				table.insert(rows,{row=row,it=it})
			end

			filterRows=function(keepScroll)
				local q=lowerU(bSearch.Text:gsub("^%s+",""):gsub("%s+$",""))
				local count=0
				for _,r in ipairs(rows) do
					local show=q=="" or lowerU(bindDisplayName(r.it)):find(q,1,true)~=nil or matchQuery(r.it.name,q)
					r.row.Visible=show
					if show then count+=1 end
				end
				bEmpty.Visible=count==0
				if not keepScroll then sc.CanvasPosition=Vector2.new(0,0) end
				task.defer(updateFade)
			end

			bSearch:GetPropertyChangedSignal("Text"):Connect(function() filterRows(false) end)
		end,true,function()
			bindsCfg.editing=false
			ctx.cancelListening()
			ctx.refreshAllBinds()
		end)
	end

	ctx.cfgReg["BindsData"]={
		get=function()
			local items={}
			for id,st in pairs(ctx.bindState) do
				items[id]={show=st.show,key=st.key,x=st.x,y=st.y,label=st.label}
			end
			return {size=bindsCfg.size,opacity=bindsCfg.opacity,items=items}
		end,
		set=function(t)
			if type(t)~="table" then return end
			if tonumber(t.size) then bindsCfg.size=math.clamp(math.floor(tonumber(t.size)+.5),36,100) end
			if tonumber(t.opacity) then bindsCfg.opacity=math.clamp(math.floor(tonumber(t.opacity)+.5),0,100) end
			local src=type(t.items)=="table" and t.items or t
			for id,v in pairs(src) do
				if ctx.bindState[id] and type(v)=="table" then
					ctx.bindState[id].show=v.show==true
					ctx.bindState[id].key=type(v.key)=="string" and v.key or nil
					ctx.bindState[id].x=tonumber(v.x)
					ctx.bindState[id].y=tonumber(v.y)
					ctx.bindState[id].label=type(v.label)=="string" and v.label~="" and v.label or nil
				end
			end
			ctx.refreshAllBinds()
		end
	}

	ctx.regBind("Toggle Menu","Toggle Menu","button",function()
		if ctx.setMenuVisible then ctx.setMenuVisible(not ctx.menuOpen) end
	end,{defKey="RightShift"})
end
