return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,addScrollFade,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.addScrollFade,ctx.fadeOutTree
	local K,C,S,player=ctx.K,ctx.C,ctx.S,ctx.player
	local tr,bindText,rawKey,lowerU=ctx.tr,ctx.bindText,ctx.rawKey,ctx.lowerU
	local Stats=game:GetService("Stats")
	local logoUrl=ctx.opts.Logo or K.LOGO or "https://github.com/holdokXD/onion/blob/main/library/image/logo.png"

	ctx.langPicked=false
	local langSyncers={}
	function ctx.setLang(langName,fromUser)
		if langName~="English" and langName~="Русский" then return end
		if fromUser then ctx.langPicked=true end
		ctx.lang=langName
		for i=#langSyncers,1,-1 do
			if not langSyncers[i]() then
				table.remove(langSyncers,i)
			end
		end
		if ctx.refreshLang then ctx.refreshLang() end
	end

	ctx.cfgReg["Language"]={
		get=function() return ctx.lang end,
		set=function(v)
			if v=="English" or v=="Русский" then
				ctx.setLang(v,false)
			end
		end
	}

	function ctx.makeLangToggle(parent,rightOffset,zIndex)
		local zi=zIndex or 8
		local isRuInit=ctx.lang=="Русский"
		local wrap=mk("Frame",parent,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-(rightOffset or 40),.5,0),
			Size=UDim2.fromOffset(58,22),
			BackgroundTransparency=1,
			ZIndex=zi
		})

		local hl=mk("Frame",wrap,{
			Position=isRuInit and UDim2.fromOffset(30,0) or UDim2.fromOffset(0,0),
			Size=UDim2.fromOffset(28,22),
			BackgroundColor3=Color3.fromRGB(22,22,26),
			BorderSizePixel=0,
			ZIndex=zi+1
		})
		round(hl,7)

		local hlInd=mk("Frame",hl,{
			AnchorPoint=Vector2.new(.5,1),
			Position=UDim2.new(.5,0,1,-2),
			Size=UDim2.fromOffset(12,2),
			BackgroundColor3=Color3.fromRGB(225,225,232),
			BorderSizePixel=0,
			ZIndex=zi+2
		})
		round(hlInd,1)

		local enBtn=mk("TextButton",wrap,{
			Position=UDim2.fromOffset(0,0),
			Size=UDim2.fromOffset(28,22),
			BackgroundTransparency=1,
			Text="EN",
			TextColor3=isRuInit and Color3.fromRGB(122,122,130) or Color3.fromRGB(236,236,242),
			TextSize=10,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=zi+3
		})

		local ruBtn=mk("TextButton",wrap,{
			Position=UDim2.fromOffset(30,0),
			Size=UDim2.fromOffset(28,22),
			BackgroundTransparency=1,
			Text="RU",
			TextColor3=isRuInit and Color3.fromRGB(236,236,242) or Color3.fromRGB(122,122,130),
			TextSize=10,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=zi+3
		})

		local hlTw=nil
		local function sync()
			if not wrap.Parent then return false end
			local isRu=ctx.lang=="Русский"
			if hlTw then hlTw:Cancel() end
			hlTw=tw(hl,.22,{Position=isRu and UDim2.fromOffset(30,0) or UDim2.fromOffset(0,0)})
			tw(enBtn,.18,{TextColor3=isRu and Color3.fromRGB(122,122,130) or Color3.fromRGB(236,236,242)},Enum.EasingStyle.Quad)
			tw(ruBtn,.18,{TextColor3=isRu and Color3.fromRGB(236,236,242) or Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad)
			return true
		end
		table.insert(langSyncers,sync)

		enBtn.MouseEnter:Connect(function() if ctx.lang=="Русский" then tw(enBtn,.15,{TextColor3=Color3.fromRGB(196,196,204)},Enum.EasingStyle.Quad) end end)
		enBtn.MouseLeave:Connect(function() if ctx.lang=="Русский" then tw(enBtn,.15,{TextColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad) end end)
		ruBtn.MouseEnter:Connect(function() if ctx.lang~="Русский" then tw(ruBtn,.15,{TextColor3=Color3.fromRGB(196,196,204)},Enum.EasingStyle.Quad) end end)
		ruBtn.MouseLeave:Connect(function() if ctx.lang~="Русский" then tw(ruBtn,.15,{TextColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad) end end)

		enBtn.Activated:Connect(function() ctx.setLang("English",true) end)
		ruBtn.Activated:Connect(function() ctx.setLang("Русский",true) end)
		return wrap
	end

	local menuW,menuH=500,300
	local menuBackdrop=mk("Frame",ctx.gui,{
		Name="MenuBackdrop",
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=Color3.new(0,0,0),
		BackgroundTransparency=1,
		BorderSizePixel=0,
		Active=false,
		Visible=false,
		ZIndex=1
	})
	ctx.menuBackdrop=menuBackdrop

	local topBar=mk("TextButton",ctx.gui,{
		Name="TopBar",
		AnchorPoint=Vector2.new(.5,0),
		Position=UDim2.new(.5,0,0,10),
		Size=UDim2.fromOffset(0,32),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundColor3=Color3.new(0,0,0),
		BorderSizePixel=0,
		Text="",
		AutoButtonColor=false,
		Visible=false,
		ZIndex=20
	})
	round(topBar,16)
	addSoftGlow(topBar,16,true)
	ctx.topBar=topBar

	local topItems={}
	ctx.topItems=topItems
	ctx.topBarApplied=false
	local gameLbl,timeLbl,fpsLbl,msLbl
	do
		local topContent=mk("Frame",topBar,{
			Size=UDim2.fromOffset(0,32),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundTransparency=1,
			ZIndex=21
		})
		mk("UIPadding",topContent,{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)})
		mk("UIListLayout",topContent,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,8),
			SortOrder=Enum.SortOrder.LayoutOrder
		})
		mk("TextLabel",topContent,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,20),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=K.TITLE,
			TextColor3=Color3.fromRGB(238,238,242),
			TextSize=12,
			Font=Enum.Font.GothamSemibold,
			ZIndex=22
		})
		local function addTopItem(key,order,initText,vis,fixedW)
			local wrap=mk("Frame",topContent,{
				LayoutOrder=order,
				BackgroundTransparency=1,
				Size=UDim2.fromOffset(0,20),
				AutomaticSize=Enum.AutomaticSize.X,
				Visible=vis==true,
				ZIndex=22
			})
			mk("UIListLayout",wrap,{
				FillDirection=Enum.FillDirection.Horizontal,
				VerticalAlignment=Enum.VerticalAlignment.Center,
				Padding=UDim.new(0,8),
				SortOrder=Enum.SortOrder.LayoutOrder
			})
			mk("Frame",wrap,{
				LayoutOrder=1,
				Size=UDim2.fromOffset(1,12),
				BackgroundColor3=Color3.fromRGB(48,48,52),
				BorderSizePixel=0,
				ZIndex=22
			})
			local t=mk("TextLabel",wrap,{
				LayoutOrder=2,
				BackgroundTransparency=1,
				Size=UDim2.fromOffset(fixedW or 0,20),
				AutomaticSize=fixedW and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
				Text=initText,
				TextColor3=Color3.fromRGB(185,185,192),
				TextSize=11,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=fixedW and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
				ZIndex=22
			})
			topItems[key]={wrap=wrap,lbl=t}
			return t
		end
		gameLbl=addTopItem("Game",2,"...",false)
		timeLbl=addTopItem("Time",3,"00:00:00",false,54)
		fpsLbl=addTopItem("FPS",4,"60 FPS",false,46)
		msLbl=addTopItem("MS",5,"0 ms",false,42)
	end

	function ctx.applyTopBar(list)
		ctx.topBarApplied=true
		local on={}
		if type(list)=="table" then
			for _,k in ipairs(list) do on[k]=true end
		end
		for k,v in pairs(topItems) do
			v.wrap.Visible=on[k]==true
		end
	end

	local menuX,menuY
	do
		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
		menuX=math.floor((vp.X-(menuW+K.PAD*2))*.5)
		menuY=math.floor((vp.Y-(menuH+K.PAD*2))*.5)
	end

	local mainCanvas=mk("CanvasGroup",ctx.gui,{
		Name="MainCanvas",
		Size=UDim2.fromOffset(menuW+K.PAD*2,menuH+K.PAD*2),
		Position=UDim2.fromOffset(menuX,menuY),
		BackgroundTransparency=1,
		GroupTransparency=1,
		Visible=false,
		ZIndex=2
	})
	ctx.mainCanvas=mainCanvas

	local frame=mk("Frame",mainCanvas,{
		Name="Main",
		Size=UDim2.fromOffset(menuW,menuH),
		Position=UDim2.fromOffset(K.PAD,K.PAD),
		BackgroundColor3=Color3.new(0,0,0),
		BorderSizePixel=0,
		Active=true,
		ZIndex=3
	})
	round(frame,25)
	addSoftGlow(frame,25,true)
	ctx.frame=frame

	local headerBar=mk("Frame",frame,{
		Name="HeaderBar",
		Size=UDim2.new(1,0,0,48),
		BackgroundTransparency=1,
		ZIndex=8
	})

	local brandRow=mk("Frame",headerBar,{
		Position=UDim2.fromOffset(12,0),
		Size=UDim2.fromOffset(0,48),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=8
	})
	mk("UIListLayout",brandRow,{
		FillDirection=Enum.FillDirection.Horizontal,
		VerticalAlignment=Enum.VerticalAlignment.Center,
		Padding=UDim.new(0,7),
		SortOrder=Enum.SortOrder.LayoutOrder
	})

	local headerLogo=mk("ImageLabel",brandRow,{
		LayoutOrder=1,
		BackgroundTransparency=1,
		Size=UDim2.fromOffset(36,36),
		Image="",
		ScaleType=Enum.ScaleType.Fit,
		ZIndex=9
	})
	round(headerLogo,8)
	if ctx.loadCustomImg and type(logoUrl)=="string" and logoUrl~="" then
		ctx.loadCustomImg(headerLogo,logoUrl,"onion_logo_v1")
	end

	local brandWrap=mk("Frame",brandRow,{
		LayoutOrder=2,
		Size=UDim2.fromOffset(0,48),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=8
	})
	mk("UIListLayout",brandWrap,{
		FillDirection=Enum.FillDirection.Vertical,
		VerticalAlignment=Enum.VerticalAlignment.Center,
		Padding=UDim.new(0,1),
		SortOrder=Enum.SortOrder.LayoutOrder
	})

	local titleRow=mk("Frame",brandWrap,{
		LayoutOrder=1,
		Size=UDim2.fromOffset(0,18),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=8
	})
	mk("UIListLayout",titleRow,{
		FillDirection=Enum.FillDirection.Horizontal,
		VerticalAlignment=Enum.VerticalAlignment.Center,
		Padding=UDim.new(0,6),
		SortOrder=Enum.SortOrder.LayoutOrder
	})

	mk("TextLabel",titleRow,{
		LayoutOrder=1,
		BackgroundTransparency=1,
		Size=UDim2.fromOffset(0,18),
		AutomaticSize=Enum.AutomaticSize.X,
		Text=K.TITLE,
		TextColor3=Color3.fromRGB(238,238,242),
		TextSize=13,
		Font=Enum.Font.GothamBold,
		TextXAlignment=Enum.TextXAlignment.Left,
		ZIndex=9
	})

	local verPill=mk("Frame",titleRow,{
		LayoutOrder=2,
		Size=UDim2.fromOffset(0,15),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundColor3=C.BG,
		BorderSizePixel=0,
		ZIndex=9
	})
	round(verPill,5)
	strokeOf(verPill,C.STROKE,1,.15)
	mk("UIPadding",verPill,{PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,5)})
	mk("TextLabel",verPill,{
		BackgroundTransparency=1,
		Size=UDim2.fromOffset(0,15),
		AutomaticSize=Enum.AutomaticSize.X,
		Text=K.VER,
		TextColor3=C.ON,
		TextSize=9,
		Font=Enum.Font.GothamSemibold,
		ZIndex=10
	})

	local subVal=ctx.opts.Subtitle or K.SUBTITLE or {"Script Hub","Скрипт Хаб"}
	local subLbl=mk("TextLabel",brandWrap,{
		LayoutOrder=2,
		BackgroundTransparency=1,
		Size=UDim2.fromOffset(0,13),
		AutomaticSize=Enum.AutomaticSize.X,
		Text=tr(subVal),
		TextColor3=Color3.fromRGB(115,115,124),
		TextSize=10,
		Font=Enum.Font.GothamMedium,
		TextXAlignment=Enum.TextXAlignment.Left,
		ZIndex=9
	})
	bindText(subLbl,subVal)

	local searchBar,searchBox,searchClear
	do
		searchBar=mk("Frame",headerBar,{
			Name="SearchBar",
			AnchorPoint=Vector2.new(0,.5),
			Position=UDim2.new(0,188,.5,0),
			Size=UDim2.new(1,-296,0,28),
			BackgroundColor3=Color3.fromRGB(14,14,17),
			BorderSizePixel=0,
			ZIndex=9
		})
		round(searchBar,10)
		local searchStroke=strokeOf(searchBar,Color3.fromRGB(38,38,44),1,0)

		local searchIcon=mk("ImageLabel",searchBar,{
			AnchorPoint=Vector2.new(0,.5),
			Position=UDim2.new(0,9,.5,0),
			Size=UDim2.fromOffset(12,12),
			BackgroundTransparency=1,
			Image=K.SEARCH,
			ImageColor3=Color3.fromRGB(122,122,130),
			ScaleType=Enum.ScaleType.Fit,
			ZIndex=10
		})

		searchBox=mk("TextBox",searchBar,{
			Size=UDim2.new(1,-48,1,0),
			Position=UDim2.fromOffset(26,0),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Text="",
			PlaceholderText="Search...",
			PlaceholderColor3=Color3.fromRGB(102,102,110),
			TextColor3=C.TXT,
			TextSize=11,
			Font=Enum.Font.GothamMedium,
			TextXAlignment=Enum.TextXAlignment.Left,
			ClearTextOnFocus=false,
			ZIndex=10
		})
		bindText(searchBox,"Search...","PlaceholderText")

		searchBox.Focused:Connect(function()
			tw(searchStroke,.16,{Color=Color3.fromRGB(78,78,90)},Enum.EasingStyle.Quad)
			tw(searchBar,.16,{BackgroundColor3=Color3.fromRGB(19,19,23)},Enum.EasingStyle.Quad)
			tw(searchIcon,.16,{ImageColor3=Color3.fromRGB(196,196,206)},Enum.EasingStyle.Quad)
		end)
		searchBox.FocusLost:Connect(function()
			tw(searchStroke,.16,{Color=Color3.fromRGB(38,38,44)},Enum.EasingStyle.Quad)
			tw(searchBar,.16,{BackgroundColor3=Color3.fromRGB(14,14,17)},Enum.EasingStyle.Quad)
			tw(searchIcon,.16,{ImageColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad)
		end)

		searchClear=mk("TextButton",searchBar,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-4,.5,0),
			Size=UDim2.fromOffset(20,20),
			BackgroundTransparency=1,
			Text="×",
			TextColor3=C.SUB,
			TextSize=16,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			Visible=false,
			ZIndex=10
		})

		local function syncSearchPos()
			local leftX=12+math.floor(brandRow.AbsoluteSize.X+.5)+10
			searchBar.Position=UDim2.new(0,leftX,.5,0)
			searchBar.Size=UDim2.new(1,-(leftX+108),0,28)
		end
		brandRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSearchPos)
		brandWrap:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSearchPos)
		titleRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSearchPos)
		subLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSearchPos)
		task.defer(syncSearchPos)
	end

	ctx.makeLangToggle(headerBar,40,8)

	local close=mk("TextButton",headerBar,{
		AnchorPoint=Vector2.new(1,.5),
		Position=UDim2.new(1,-10,.5,0),
		Size=UDim2.fromOffset(26,26),
		BackgroundTransparency=1,
		Text="×",
		TextColor3=C.SUB,
		TextSize=24,
		Font=Enum.Font.GothamBold,
		AutoButtonColor=false,
		ZIndex=9
	})

	mk("Frame",frame,{
		Size=UDim2.new(1,-28,0,1),
		Position=UDim2.fromOffset(14,48),
		BackgroundColor3=Color3.fromRGB(30,30,34),
		BorderSizePixel=0,
		ZIndex=5
	})

	local resizeHandle=mk("TextButton",frame,{
		Name="ResizeHandle",
		Size=UDim2.fromOffset(24,24),
		Position=UDim2.new(1,-24,1,-24),
		BackgroundTransparency=1,
		Text="",
		AutoButtonColor=false,
		ZIndex=14
	})

	local grip1=mk("Frame",resizeHandle,{
		AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromOffset(12,13),
		Size=UDim2.fromOffset(10,1),
		Rotation=-45,
		BackgroundColor3=Color3.fromRGB(78,78,84),
		BorderSizePixel=0,
		ZIndex=15
	})
	round(grip1,1)

	local grip2=mk("Frame",resizeHandle,{
		AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromOffset(14,15),
		Size=UDim2.fromOffset(6,1),
		Rotation=-45,
		BackgroundColor3=Color3.fromRGB(78,78,84),
		BorderSizePixel=0,
		ZIndex=15
	})
	round(grip2,1)

	local menuGroup=mk("Frame",frame,{
		Name="MenuGroup",
		Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,
		ZIndex=3
	})

	mk("Frame",menuGroup,{
		Size=UDim2.new(0,1,1,-68),
		Position=UDim2.new(1,-126,0,56),
		BackgroundColor3=Color3.fromRGB(30,30,34),
		BorderSizePixel=0,
		ZIndex=4
	})

	local sidebar=mk("Frame",menuGroup,{
		Name="Sidebar",
		Size=UDim2.new(0,106,1,-70),
		Position=UDim2.new(1,-116,0,56),
		BackgroundTransparency=1,
		ZIndex=4
	})

	local tabHighlight=mk("Frame",sidebar,{
		Size=UDim2.new(1,0,0,32),
		BackgroundColor3=Color3.fromRGB(22,22,26),
		BorderSizePixel=0,
		Visible=false,
		ZIndex=5
	})
	round(tabHighlight,10)
	do
		local tabInd=mk("Frame",tabHighlight,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-6,.5,0),
			Size=UDim2.fromOffset(3,16),
			BackgroundColor3=Color3.fromRGB(225,225,232),
			BorderSizePixel=0,
			ZIndex=6
		})
		round(tabInd,2)
	end

	local pagesHolder=mk("Frame",menuGroup,{
		Name="Pages",
		Size=UDim2.new(1,-150,1,-70),
		Position=UDim2.fromOffset(14,56),
		BackgroundTransparency=1,
		ClipsDescendants=true,
		ZIndex=4
	})
	ctx.pagesHolder=pagesHolder

	mk("Frame",menuGroup,{
		Position=UDim2.fromOffset(10,51),
		Size=UDim2.new(1,-142,0,7),
		BackgroundColor3=Color3.new(0,0,0),
		BorderSizePixel=0,
		Active=false,
		ZIndex=13
	})

	mk("Frame",menuGroup,{
		Position=UDim2.new(0,10,1,-16),
		Size=UDim2.new(1,-142,0,7),
		BackgroundColor3=Color3.new(0,0,0),
		BorderSizePixel=0,
		Active=false,
		ZIndex=13
	})

	local emptyPage=mk("Frame",pagesHolder,{
		Name="EmptyPage",
		Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,
		Visible=false,
		ZIndex=5
	})
	lbl(emptyPage,":(",UDim2.fromScale(1,1),UDim2.new(),C.SUB,42,Enum.Font.GothamBold,Enum.TextXAlignment.Center,6)

	local popupLayer=mk("Frame",ctx.gui,{
		Name="PopupLayer",
		Size=UDim2.fromScale(1,1),
		BackgroundTransparency=1,
		Visible=false,
		ZIndex=40
	})

	local popupBackdrop=mk("TextButton",popupLayer,{
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=Color3.new(0,0,0),
		BackgroundTransparency=1,
		BorderSizePixel=0,
		Text="",
		AutoButtonColor=false,
		ZIndex=40
	})
	local popupBackCorner=round(popupBackdrop,0)

	local popupCanvas=mk("CanvasGroup",popupLayer,{
		Name="PopupCanvas",
		AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromScale(.5,.5),
		Size=UDim2.fromOffset(244+K.PAD*2,250+K.PAD*2),
		BackgroundTransparency=1,
		GroupTransparency=1,
		ZIndex=41
	})

	local popupCard=mk("Frame",popupCanvas,{
		AnchorPoint=Vector2.new(.5,.5),
		Position=UDim2.fromScale(.5,.5),
		Size=UDim2.fromOffset(244,250),
		BackgroundColor3=Color3.fromRGB(13,13,15),
		BorderSizePixel=0,
		Active=true,
		ZIndex=42
	})
	round(popupCard,18)
	addSoftGlow(popupCard,18,true)
	ctx.popupCard=popupCard

	local popupTitle=lbl(popupCard,"",UDim2.new(1,-46,0,28),UDim2.fromOffset(14,6),C.TXT,13,Enum.Font.GothamSemibold,nil,43)

	local popupClose=mk("TextButton",popupCard,{
		Size=UDim2.fromOffset(26,26),
		Position=UDim2.new(1,-32,0,7),
		BackgroundTransparency=1,
		Text="×",
		TextColor3=C.SUB,
		TextSize=22,
		Font=Enum.Font.GothamBold,
		AutoButtonColor=false,
		ZIndex=43
	})

	mk("Frame",popupCard,{
		Size=UDim2.new(1,-24,0,1),
		Position=UDim2.fromOffset(12,38),
		BackgroundColor3=Color3.fromRGB(30,30,34),
		BorderSizePixel=0,
		ZIndex=43
	})

	local popupBody=mk("Frame",popupCard,{
		Size=UDim2.new(1,-20,1,-58),
		Position=UDim2.fromOffset(10,48),
		BackgroundTransparency=1,
		ZIndex=43
	})

	ctx.menuOpen,ctx.closing=false,false
	local menuBusy,popupOpen,popupAnchored=false,false,false
	local popupId=0
	local menuTween,menuBgTween=nil,nil
	local activeDrag=nil
	local onPopupClose=nil
	local lockedScrolls={}

	local function unlockScrolls()
		for sc,en in pairs(lockedScrolls) do
			if sc.Parent then sc.ScrollingEnabled=en end
		end
		table.clear(lockedScrolls)
	end

	function ctx.lockScrolls(fromObj)
		unlockScrolls()
		local cur=fromObj
		while cur do
			if cur:IsA("ScrollingFrame") then
				lockedScrolls[cur]=cur.ScrollingEnabled
				cur.ScrollingEnabled=false
			end
			cur=cur.Parent
		end
	end

	function ctx.stopDrag()
		if not activeDrag then return end
		local cb=activeDrag.onEnd
		activeDrag=nil
		unlockScrolls()
		if cb then cb() end
	end

	function ctx.startDrag(input,onMove,onEnd)
		if activeDrag then return false end
		activeDrag={input=input,onMove=onMove,onEnd=onEnd,pos=input.Position,dirty=false}
		return true
	end

	function ctx.isDragging()
		return activeDrag~=nil
	end

	ctx.regConn(S.UIS.InputChanged:Connect(function(i)
		if not activeDrag then return end
		if activeDrag.input.UserInputType==Enum.UserInputType.Touch then
			if i~=activeDrag.input then return end
		elseif i.UserInputType~=Enum.UserInputType.MouseMovement then
			return
		end
		activeDrag.pos=i.Position
		activeDrag.dirty=true
	end))

	ctx.regConn(S.UIS.InputEnded:Connect(function(i)
		if not activeDrag then return end
		if i==activeDrag.input or (activeDrag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1) then
			ctx.stopDrag()
		end
	end))

	ctx.regConn(S.UIS.WindowFocusReleased:Connect(ctx.stopDrag))

	task.spawn(function()
		for _=1,5 do
			if not ctx.onion.Parent then return end
			local ok,info=pcall(S.Market.GetProductInfo,S.Market,game.PlaceId)
			if ok and info and type(info.Name)=="string" and info.Name:match("%S") and not info.Name:lower():match("^%s*ugc%s*$") then
				gameLbl.Text=info.Name
				return
			end
			task.wait(.4)
		end
		if gameLbl.Parent and gameLbl.Text=="..." then
			gameLbl.Text="Place "..game.PlaceId
		end
	end)

	task.spawn(function()
		while timeLbl.Parent do
			local s=math.floor(os.clock()-ctx.started)
			timeLbl.Text=string.format("%02d:%02d:%02d",math.floor(s/3600),math.floor(s%3600/60),s%60)
			task.wait(1)
		end
	end)

	local function getPing()
		local ok,val=pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		if ok and type(val)=="number" then
			return math.floor(val+.5)
		end
		local ok2,val2=pcall(player.GetNetworkPing,player)
		if ok2 and type(val2)=="number" then
			return math.floor(val2*1000+.5)
		end
		return 0
	end

	do
		local frames,lastFps=0,os.clock()
		ctx.regConn(S.RS.RenderStepped:Connect(function()
			if activeDrag and activeDrag.dirty then
				activeDrag.dirty=false
				if activeDrag.onMove then activeDrag.onMove(activeDrag.pos) end
			end
			frames+=1
			local now=os.clock()
			if now-lastFps>=.4 then
				fpsLbl.Text=math.floor(frames/(now-lastFps)+.5).." FPS"
				msLbl.Text=getPing().." ms"
				frames,lastFps=0,now
			end
		end))
	end

	function ctx.bindDrag(target,onMove)
		target.InputBegan:Connect(function(i)
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			if ctx.startDrag(i,function(pos)
				if not target.Parent then ctx.stopDrag() return end
				onMove(pos)
			end) then
				ctx.lockScrolls(target)
				onMove(i.Position)
			end
		end)
	end

	local function menuCenter()
		return UDim2.fromOffset(menuX+math.floor((menuW+K.PAD*2)*.5),menuY+math.floor((menuH+K.PAD*2)*.5))
	end

	local function syncPopupPos()
		if not popupOpen or not popupAnchored then return end
		local p=menuCenter()
		popupBackdrop.Size=UDim2.fromOffset(menuW,menuH)
		popupBackdrop.Position=p
		popupCanvas.Position=p
	end

	local function applyMenuSize(w,h)
		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
		local nw=math.clamp(math.floor(w+.5),K.MIN_W,math.min(K.MAX_W,math.max(K.MIN_W,vp.X-20)))
		local nh=math.clamp(math.floor(h+.5),K.MIN_H,math.min(K.MAX_H,math.max(K.MIN_H,vp.Y-64)))
		if nw==menuW and nh==menuH then return end
		menuW,menuH=nw,nh
		mainCanvas.Size=UDim2.fromOffset(menuW+K.PAD*2,menuH+K.PAD*2)
		frame.Size=UDim2.fromOffset(menuW,menuH)
		syncPopupPos()
	end

	do
		local function setGripColor(c)
			tw(grip1,.15,{BackgroundColor3=c},Enum.EasingStyle.Quad)
			tw(grip2,.15,{BackgroundColor3=c},Enum.EasingStyle.Quad)
		end
		resizeHandle.MouseEnter:Connect(function() setGripColor(Color3.fromRGB(175,175,182)) end)
		resizeHandle.MouseLeave:Connect(function() if not activeDrag then setGripColor(Color3.fromRGB(78,78,84)) end end)
		resizeHandle.InputBegan:Connect(function(i)
			if activeDrag then return end
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			local startMouse=i.Position
			local startW,startH=menuW,menuH
			setGripColor(Color3.fromRGB(220,220,226))
			ctx.startDrag(i,function(pos)
				local d=pos-startMouse
				applyMenuSize(startW+d.X,startH+d.Y)
			end,function()
				setGripColor(Color3.fromRGB(78,78,84))
			end)
		end)
	end

	ctx.cfgReg["MenuSize"]={
		get=function() return {w=menuW,h=menuH} end,
		set=function(t)
			if type(t)=="table" and tonumber(t.w) and tonumber(t.h) then
				applyMenuSize(tonumber(t.w),tonumber(t.h))
			end
		end
	}

	function ctx.closePopup()
		if not popupOpen then return end
		popupId+=1
		local id=popupId
		popupOpen=false
		popupAnchored=false
		ctx.stopDrag()
		local cb=onPopupClose
		onPopupClose=nil
		if cb then cb() end
		ctx.clearConns(ctx.popupConns)
		ctx.cancelTweens(ctx.popupTweens)
		tw(popupBackdrop,.18,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In,ctx.popupTweens)
		tw(popupCanvas,.18,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In,ctx.popupTweens).Completed:Connect(function()
			if id==popupId and not popupOpen and popupLayer.Parent then
				popupLayer.Visible=false
				local rl=popupCard:FindFirstChild("RenameLayer")
				if rl then rl:Destroy() end
				for _,c in ipairs(popupBody:GetChildren()) do c:Destroy() end
			end
		end)
	end

	function ctx.openPopup(title,w,h,build,anchored,onClose)
		popupId+=1
		ctx.stopDrag()
		if onPopupClose then
			local prevCb=onPopupClose
			onPopupClose=nil
			prevCb()
		end
		ctx.clearConns(ctx.popupConns)
		ctx.cancelTweens(ctx.popupTweens)
		local oldRl=popupCard:FindFirstChild("RenameLayer")
		if oldRl then oldRl:Destroy() end
		for _,c in ipairs(popupBody:GetChildren()) do c:Destroy() end
		popupAnchored=anchored==true
		onPopupClose=onClose
		popupTitle.Text=tr(title)
		local pw,ph=w or 244,h or 250
		popupCanvas.Size=UDim2.fromOffset(pw+K.PAD*2,ph+K.PAD*2)
		popupCard.Size=UDim2.fromOffset(pw,ph)
		if popupAnchored then
			local p=menuCenter()
			popupBackdrop.AnchorPoint=Vector2.new(.5,.5)
			popupBackdrop.Size=UDim2.fromOffset(menuW,menuH)
			popupBackdrop.Position=p
			popupBackCorner.CornerRadius=UDim.new(0,25)
			popupCanvas.Position=p
		else
			popupBackdrop.AnchorPoint=Vector2.new(0,0)
			popupBackdrop.Size=UDim2.fromScale(1,1)
			popupBackdrop.Position=UDim2.new()
			popupBackCorner.CornerRadius=UDim.new(0,0)
			popupCanvas.Position=UDim2.fromScale(.5,.5)
		end
		popupBackdrop.BackgroundTransparency=1
		popupCanvas.GroupTransparency=1
		popupLayer.Visible=true
		popupOpen=true
		build(popupBody)
		tw(popupBackdrop,.22,{BackgroundTransparency=popupAnchored and .42 or .35},Enum.EasingStyle.Quad,Enum.EasingDirection.Out,ctx.popupTweens)
		tw(popupCanvas,.22,{GroupTransparency=0},Enum.EasingStyle.Quad,Enum.EasingDirection.Out,ctx.popupTweens)
	end

	popupBackdrop.Activated:Connect(ctx.closePopup)
	popupClose.Activated:Connect(ctx.closePopup)
	popupClose.MouseEnter:Connect(function() tw(popupClose,.16,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
	popupClose.MouseLeave:Connect(function() tw(popupClose,.16,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

	local tabs,tabOrder,tabSeq={},{},0
	local pageTweens,hlTween={},nil
	local settingsTab=nil
	local searchPage,searchEmpty,restoreSearch=nil,nil,nil
	local suppressSearch=false
	ctx.tabs=tabs
	ctx.tabOrder=tabOrder
	ctx.activeTab=nil

	local function cancelPageTweens()
		for k,t in pairs(pageTweens) do
			t:Cancel()
			pageTweens[k]=nil
		end
	end

	local function animatePageIn(page,offsetY)
		if not page or not page.Parent then return end
		if pageTweens[page] then
			pageTweens[page]:Cancel()
			pageTweens[page]=nil
		end
		local dy=offsetY or 16
		page.Position=UDim2.fromOffset(0,dy)
		page.Visible=true
		pageTweens[page]=tw(page,.24,{Position=UDim2.fromOffset(0,0)},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	end

	local function clearSearchSilent()
		if searchBox.Text~="" then
			suppressSearch=true
			searchBox.Text=""
			suppressSearch=false
		end
		if restoreSearch then restoreSearch() end
		searchClear.Visible=false
		if searchPage then
			searchPage.Visible=false
			searchPage.Position=UDim2.fromScale(0,0)
		end
		if searchEmpty then searchEmpty.Visible=false end
	end

	local function layoutTabs()
		local anyIcon=false
		for _,t in ipairs(tabOrder) do
			if t.icon then anyIcon=true break end
		end
		for i,t in ipairs(tabOrder) do
			t.order=i
			t.btn.Position=UDim2.fromOffset(0,(i-1)*38)
			if anyIcon then
				t.txt.Position=UDim2.fromOffset(29,0)
				t.txt.Size=UDim2.new(1,-40,1,0)
				t.txt.TextXAlignment=Enum.TextXAlignment.Left
			else
				t.txt.Position=UDim2.fromOffset(4,0)
				t.txt.Size=UDim2.new(1,-14,1,0)
				t.txt.TextXAlignment=Enum.TextXAlignment.Center
			end
		end
		if ctx.activeTab and tabs[ctx.activeTab] then
			tabHighlight.Position=UDim2.fromOffset(0,(tabs[ctx.activeTab].order-1)*38)
		end
	end

	function ctx.showEmptyPage()
		clearSearchSilent()
		ctx.closePopup()
		tabSeq+=1
		ctx.activeTab=nil
		cancelPageTweens()
		if hlTween then hlTween:Cancel() hlTween=nil end
		tabHighlight.Visible=false
		for _,t in pairs(tabs) do
			t.page.Visible=false
			t.page.Position=UDim2.fromScale(0,0)
			tw(t.txt,.2,{TextColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad)
			if t.icon then tw(t.icon,.2,{ImageColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad) end
		end
		animatePageIn(emptyPage,14)
	end

	function ctx.selectTab(name)
		local key=rawKey(name)
		if not tabs[key] then
			ctx.showEmptyPage()
			return
		end
		local wasSearching=(searchPage and searchPage.Visible) or searchBox.Text~=""
		if not wasSearching and ctx.activeTab==key then return end

		ctx.closePopup()
		emptyPage.Visible=false
		tabSeq+=1
		local seq=tabSeq

		if wasSearching then
			searchBox:ReleaseFocus()
			clearSearchSilent()
		end

		local prev=ctx.activeTab and tabs[ctx.activeTab]
		local nxt=tabs[key]
		ctx.activeTab=key

		cancelPageTweens()
		if hlTween then hlTween:Cancel() hlTween=nil end

		for k,t in pairs(tabs) do
			local on=k==key
			local col=on and Color3.fromRGB(236,236,242) or Color3.fromRGB(122,122,130)
			tw(t.txt,.18,{TextColor3=col},Enum.EasingStyle.Quad)
			if t.icon then tw(t.icon,.18,{ImageColor3=col},Enum.EasingStyle.Quad) end
			if k~=key and (wasSearching or not prev or k~=prev.key) then
				t.page.Visible=false
				t.page.Position=UDim2.fromScale(0,0)
			end
		end

		local targetPos=UDim2.fromOffset(0,(nxt.order-1)*38)
		tabHighlight.Visible=true
		if not prev then
			tabHighlight.Position=targetPos
			nxt.page.Position=UDim2.fromScale(0,0)
			nxt.page.Visible=true
			return
		end

		hlTween=tw(tabHighlight,.26,{Position=targetPos},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)

		if wasSearching or prev==nxt then
			nxt.page.Position=UDim2.fromScale(0,0)
			animatePageIn(nxt.page,18)
			return
		end

		local dir=nxt.order>prev.order and 1 or -1
		prev.page.Visible=true
		nxt.page.Position=UDim2.fromScale(0,dir*1.06)
		nxt.page.Visible=true

		pageTweens[prev.page]=tw(prev.page,.28,{Position=UDim2.fromScale(0,-dir*1.06)},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		local nt=tw(nxt.page,.28,{Position=UDim2.fromScale(0,0)},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		pageTweens[nxt.page]=nt
		nt.Completed:Connect(function()
			if seq==tabSeq and prev.page~=nxt.page and prev.page.Parent then
				prev.page.Visible=false
				prev.page.Position=UDim2.fromScale(0,0)
			end
		end)
	end

	function ctx.selectTabByIndex(idx)
		if type(idx)=="number" and idx>=1 and math.floor(idx)==idx and tabOrder[idx] then
			ctx.selectTab(tabOrder[idx].key)
		else
			ctx.showEmptyPage()
		end
	end

	function ctx.createTab(name,isSettings,iconArg)
		local key=rawKey(name)
		local iconSpec=iconArg or (type(name)=="table" and (name.icon or name[3]))

		local btn=mk("TextButton",sidebar,{
			Size=UDim2.new(1,0,0,32),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=6
		})

		local iconImg=nil
		if type(iconSpec)=="string" and iconSpec~="" then
			iconImg=mk("ImageLabel",btn,{
				AnchorPoint=Vector2.new(0,.5),
				Position=UDim2.new(0,8,.5,0),
				Size=UDim2.fromOffset(14,14),
				BackgroundTransparency=1,
				Image="",
				ImageColor3=Color3.fromRGB(122,122,130),
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=7
			})
			ctx.applyIcon(iconImg,iconSpec,"tab_"..key)
		end

		local txtLbl=lbl(btn,tr(name),UDim2.new(1,-40,1,0),UDim2.fromOffset(29,0),Color3.fromRGB(122,122,130),12,Enum.Font.GothamMedium,Enum.TextXAlignment.Left,7)
		bindText(txtLbl,name)

		local page=mk("Frame",pagesHolder,{
			Name=key,
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			Visible=false,
			ZIndex=5
		})
		btn.MouseEnter:Connect(function()
			if ctx.activeTab~=key then
				tw(txtLbl,.15,{TextColor3=Color3.fromRGB(196,196,204)},Enum.EasingStyle.Quad)
				if iconImg then tw(iconImg,.15,{ImageColor3=Color3.fromRGB(196,196,204)},Enum.EasingStyle.Quad) end
			end
		end)
		btn.MouseLeave:Connect(function()
			if ctx.activeTab~=key then
				tw(txtLbl,.15,{TextColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad)
				if iconImg then tw(iconImg,.15,{ImageColor3=Color3.fromRGB(122,122,130)},Enum.EasingStyle.Quad) end
			end
		end)
		btn.Activated:Connect(function() ctx.selectTab(key) end)

		local t={key=key,label=name,order=1,btn=btn,txt=txtLbl,icon=iconImg,page=page}
		tabs[key]=t
		if isSettings then
			settingsTab=t
			table.insert(tabOrder,t)
		elseif settingsTab then
			table.insert(tabOrder,#tabOrder,t)
		else
			table.insert(tabOrder,t)
		end
		layoutTabs()
		return page
	end

	function ctx.createColumns(page,noReg)
		local tabObj=tabs[page.Name]
		local tabLabel=tabObj and tabObj.label or page.Name

		local mainSc=mk("ScrollingFrame",page,{
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			ScrollBarThickness=0,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,
			CanvasSize=UDim2.new(),
			ScrollingDirection=Enum.ScrollingDirection.Y,
			ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
			ZIndex=5
		})
		mk("UIPadding",mainSc,{PaddingTop=UDim.new(0,3),PaddingBottom=UDim.new(0,6),PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,2)})
		mk("UIListLayout",mainSc,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(mainSc,Color3.new(0,0,0),12,13)

		local colsRow=mk("Frame",mainSc,{
			LayoutOrder=0,
			Size=UDim2.new(1,0,0,0),
			BackgroundTransparency=1,
			Visible=false,
			ZIndex=5
		})

		local function makeCol(pos)
			local f=mk("Frame",colsRow,{
				Size=UDim2.new(.5,-4,0,0),
				Position=pos,
				BackgroundTransparency=1,
				ZIndex=5
			})
			local l=mk("UIListLayout",f,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
			return f,l
		end

		local left,leftList=makeCol(UDim2.fromOffset(0,0))
		local right,rightList=makeCol(UDim2.new(.5,4,0,0))

		local function syncCols()
			local lh,rh=leftList.AbsoluteContentSize.Y,rightList.AbsoluteContentSize.Y
			local maxH=math.max(lh,rh)
			left.Size=UDim2.new(.5,-4,0,lh)
			right.Size=UDim2.new(.5,-4,0,rh)
			colsRow.Size=UDim2.new(1,0,0,maxH)
			colsRow.Visible=maxH>0
		end
		leftList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCols)
		rightList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCols)

		local emptyLbl=not noReg and lbl(page,":(",UDim2.fromScale(1,1),UDim2.new(),C.SUB,42,Enum.Font.GothamBold,Enum.TextXAlignment.Center,6) or nil
		if emptyLbl then
			local function updateEmpty()
				local has=false
				for _,c in ipairs(mainSc:GetChildren()) do
					if c:IsA("Frame") and c~=colsRow and c.Visible then has=true break end
				end
				if not has then
					for _,col in ipairs({left,right}) do
						for _,c in ipairs(col:GetChildren()) do
							if c:IsA("Frame") and c.Visible then has=true break end
						end
						if has then break end
					end
				end
				emptyLbl.Visible=not has
			end
			mainSc.ChildAdded:Connect(updateEmpty)
			mainSc.ChildRemoved:Connect(updateEmpty)
			left.ChildAdded:Connect(updateEmpty)
			left.ChildRemoved:Connect(updateEmpty)
			right.ChildAdded:Connect(updateEmpty)
			right.ChildRemoved:Connect(updateEmpty)
			updateEmpty()
		end

		local rowOrd=0
		local function addSection(col,title,rawTitle)
			local open=true
			local hdrH=28
			local secName=title or "Section"
			local ord=0
			if col==mainSc then
				rowOrd+=1
				ord=rowOrd
			elseif colsRow.LayoutOrder==0 then
				rowOrd+=1
				colsRow.LayoutOrder=rowOrd
			end

			local box=mk("Frame",col,{
				LayoutOrder=ord,
				Size=UDim2.new(1,0,0,hdrH+16),
				BackgroundColor3=Color3.fromRGB(11,11,13),
				BorderSizePixel=0,
				ClipsDescendants=true,
				ZIndex=5
			})
			round(box,16)
			strokeOf(box,Color3.fromRGB(30,30,35))

			local hdr=mk("TextButton",box,{
				Size=UDim2.new(1,0,0,hdrH),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=6
			})
			local titleL=lbl(hdr,rawTitle and tostring(secName) or tr(secName),UDim2.new(1,-34,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,7)
			if not rawTitle then bindText(titleL,secName) end
			local arrow=lbl(hdr,"›",UDim2.fromOffset(18,18),UDim2.new(1,-24,0,5),C.SUB,16,Enum.Font.GothamBold,Enum.TextXAlignment.Center,7)
			arrow.Rotation=90

			local line=mk("Frame",box,{
				Size=UDim2.new(1,-20,0,1),
				Position=UDim2.fromOffset(10,hdrH-1),
				BackgroundColor3=Color3.fromRGB(26,26,30),
				BorderSizePixel=0,
				ZIndex=6
			})

			local body=mk("Frame",box,{
				Size=UDim2.new(1,0,0,16),
				Position=UDim2.fromOffset(0,hdrH),
				BackgroundTransparency=1,
				ZIndex=6
			})
			mk("UIPadding",body,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
			local list=mk("UIListLayout",body,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})

			local boxTween=nil
			local function refresh(anim)
				local contentH=list.AbsoluteContentSize.Y+16
				body.Size=UDim2.new(1,0,0,contentH)
				local targetSize=UDim2.new(1,0,0,open and (hdrH+contentH) or hdrH)
				if boxTween then boxTween:Cancel() boxTween=nil end
				if anim then
					boxTween=tw(box,.24,{Size=targetSize})
					tw(arrow,.2,{Rotation=open and 90 or 0},Enum.EasingStyle.Quad)
					tw(line,.18,{BackgroundTransparency=open and 0 or 1},Enum.EasingStyle.Quad)
				else
					box.Size=targetSize
					arrow.Rotation=open and 90 or 0
					line.BackgroundTransparency=open and 0 or 1
				end
			end

			hdr.Activated:Connect(function()
				open=not open
				refresh(true)
			end)

			list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				if open then refresh(false) end
			end)
			task.defer(refresh,false)

			if not noReg then
				ctx.secMeta[body]={tab=tabLabel,sec=secName,full=(col==mainSc)}
			end
			return body
		end

		return left,right,addSection,mainSc
	end

	local applySearch
	do
		searchPage=mk("Frame",pagesHolder,{
			Name="SearchPage",
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			Visible=false,
			ZIndex=7
		})
		local searchLeft,searchRight,searchSec,searchSc=ctx.createColumns(searchPage,true)
		searchEmpty=lbl(searchPage,":(",UDim2.fromScale(1,1),UDim2.new(),C.SUB,42,Enum.Font.GothamBold,Enum.TextXAlignment.Center,8)
		searchEmpty.Visible=false
		local searchBoxes={}

		local function clearSearchCols()
			for _,b in ipairs(searchBoxes) do
				if b and b.Parent then b:Destroy() end
			end
			table.clear(searchBoxes)
			searchSc.CanvasPosition=Vector2.new(0,0)
		end

		restoreSearch=function()
			for _,it in ipairs(ctx.movedItems) do
				local targetParent=it.parent or it.body
				if it.obj and it.obj.Parent and targetParent and targetParent.Parent then
					if it.size then it.obj.Size=it.size end
					it.obj.LayoutOrder=it.order
					it.obj.Parent=targetParent
				end
			end
			table.clear(ctx.movedItems)
			clearSearchCols()
		end

		local function lockSiblingOrders(parent)
			if not parent then return end
			local items={}
			local seen,needFix={},false
			for idx,c in ipairs(parent:GetChildren()) do
				if c:IsA("GuiObject") then
					local o=c.LayoutOrder
					if seen[o] then needFix=true end
					seen[o]=true
					table.insert(items,{obj=c,order=o,idx=idx})
				end
			end
			if not needFix then return end
			table.sort(items,function(a,b)
				if a.order~=b.order then return a.order<b.order end
				return a.idx<b.idx
			end)
			for i,v in ipairs(items) do
				v.obj.LayoutOrder=i
			end
		end

		local function matchActiveLang(val,q)
			if val==nil then return false end
			return lowerU(tr(val)):find(q,1,true)~=nil
		end

		local function matchGuiText(obj,q)
			if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and obj.Text~="" then
				if lowerU(obj.Text):find(q,1,true) then return true end
			elseif obj:IsA("TextBox") and obj.Visible then
				if (obj.Text~="" and lowerU(obj.Text):find(q,1,true)) or (obj.PlaceholderText~="" and lowerU(obj.PlaceholderText):find(q,1,true)) then
					return true
				end
			end
			for _,d in ipairs(obj:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.Text~="" then
					if lowerU(d.Text):find(q,1,true) then return true end
				elseif d:IsA("TextBox") and d.Visible then
					if (d.Text~="" and lowerU(d.Text):find(q,1,true)) or (d.PlaceholderText~="" and lowerU(d.PlaceholderText):find(q,1,true)) then
						return true
					end
				end
			end
			return false
		end

		local function isSearchableItem(obj)
			if obj.Size.Y.Scale>0 then return false end
			if obj.Size.X.Scale==0 and obj.Size.X.Offset<=4 then return false end
			if obj.Size.Y.Scale==0 and obj.Size.Y.Offset<=4 and obj.AutomaticSize==Enum.AutomaticSize.None then return false end
			if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and obj.Text~="" then return true end
			if obj:IsA("TextBox") and obj.Visible and (obj.Text~="" or obj.PlaceholderText~="") then return true end
			for _,d in ipairs(obj:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and d.Text~="" then return true end
				if d:IsA("TextBox") and d.Visible and (d.Text~="" or d.PlaceholderText~="") then return true end
			end
			return false
		end

		local function isPureContainer(obj)
			if not obj:IsA("Frame") or obj.BackgroundTransparency<0.99 then return false end
			if obj:FindFirstChildOfClass("UIStroke") then return false end
			for _,c in ipairs(obj:GetChildren()) do
				if c:IsA("TextLabel") or c:IsA("TextButton") or c:IsA("TextBox") or c:IsA("ImageLabel") or c:IsA("ImageButton") then
					return false
				end
			end
			if obj:FindFirstChildOfClass("UIListLayout") or obj:FindFirstChildOfClass("UIGridLayout") then return true end
			for _,c in ipairs(obj:GetChildren()) do
				if c:IsA("Frame") and (c:FindFirstChildOfClass("UIListLayout") or c:FindFirstChildOfClass("UIGridLayout")) then
					return true
				end
			end
			return false
		end

		local function isFullObj(obj)
			local cur=obj
			while cur and cur~=pagesHolder do
				local m=ctx.secMeta[cur]
				if m and m.full then return true end
				cur=cur.Parent
			end
			return false
		end

		applySearch=function()
			if suppressSearch then return end
			local wasSearching=searchPage.Visible
			restoreSearch()
			local raw=searchBox.Text:gsub("^%s+",""):gsub("%s+$","")
			searchClear.Visible=raw~=""
			if raw=="" then
				cancelPageTweens()
				searchPage.Visible=false
				searchPage.Position=UDim2.fromScale(0,0)
				searchEmpty.Visible=false
				if ctx.activeTab and tabs[ctx.activeTab] then
					emptyPage.Visible=false
					if wasSearching then
						animatePageIn(tabs[ctx.activeTab].page,14)
					else
						tabs[ctx.activeTab].page.Visible=true
						tabs[ctx.activeTab].page.Position=UDim2.fromScale(0,0)
					end
				else
					if wasSearching then
						animatePageIn(emptyPage,14)
					else
						emptyPage.Visible=true
					end
				end
				return
			end

			ctx.closePopup()
			emptyPage.Visible=false
			local q=lowerU(raw)
			cancelPageTweens()
			for _,t in pairs(tabs) do
				t.page.Visible=false
				t.page.Position=UDim2.fromScale(0,0)
			end

			local groups,groupOrder={},{}
			local regObjs,pickedObjs={},{}

			local function addMatch(obj,tabVal,secVal)
				if not obj or not obj.Parent or pickedObjs[obj] then return end
				pickedObjs[obj]=true
				local key=tr(tabVal).." · "..tr(secVal)
				if not groups[key] then
					groups[key]={items={},full=false}
					table.insert(groupOrder,key)
				end
				if isFullObj(obj) then groups[key].full=true end
				table.insert(groups[key].items,obj)
			end

			for _,it in ipairs(ctx.searchReg) do
				if it.obj and it.obj.Parent then
					regObjs[it.obj]=true
					if matchActiveLang(it.name,q) or matchActiveLang(it.sec,q) or matchActiveLang(it.tab,q) or matchGuiText(it.obj,q) then
						addMatch(it.obj,it.tab,it.sec)
					end
				end
			end

			local function scanContainer(container,meta,secMatch)
				for _,child in ipairs(container:GetChildren()) do
					if child:IsA("GuiObject") and child.Visible then
						if regObjs[child] or pickedObjs[child] then
						elseif isPureContainer(child) then
							scanContainer(child,meta,secMatch)
						elseif isSearchableItem(child) and (secMatch or matchGuiText(child,q)) then
							addMatch(child,meta.tab,meta.sec)
						end
					end
				end
			end

			for body,meta in pairs(ctx.secMeta) do
				if body and body.Parent and not body:IsDescendantOf(searchPage) then
					local secMatch=matchActiveLang(meta.sec,q) or matchActiveLang(meta.tab,q)
					scanContainer(body,meta,secMatch)
				end
			end

			local function hasPickedAncestor(obj)
				local cur=obj.Parent
				while cur and cur~=pagesHolder do
					if pickedObjs[cur] then return true end
					cur=cur.Parent
				end
				return false
			end

			local colIdx=0
			for _,key in ipairs(groupOrder) do
				local g=groups[key]
				local moveList={}
				for _,obj in ipairs(g.items) do
					if obj and obj.Parent and not hasPickedAncestor(obj) then
						table.insert(moveList,obj)
					end
				end
				if #moveList>0 then
					local col
					if g.full then
						col=searchSc
					else
						colIdx+=1
						col=(colIdx%2==1) and searchLeft or searchRight
					end
					local body=searchSec(col,key,true)
					if body and body.Parent then
						table.insert(searchBoxes,body.Parent)
					end
					for idx,obj in ipairs(moveList) do
						local origParent=obj.Parent
						if origParent then
							lockSiblingOrders(origParent)
							local origSize=obj.Size
							table.insert(ctx.movedItems,{obj=obj,parent=origParent,order=obj.LayoutOrder,size=origSize})
							if origSize.X.Scale<1 or origSize.X.Offset~=0 then
								obj.Size=UDim2.new(1,0,origSize.Y.Scale,origSize.Y.Offset)
							end
							obj.LayoutOrder=idx
							obj.Parent=body
						end
					end
				end
			end

			searchEmpty.Visible=#searchBoxes==0
			if not wasSearching then
				animatePageIn(searchPage,14)
			else
				searchPage.Position=UDim2.fromScale(0,0)
				searchPage.Visible=true
			end
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)
		searchClear.MouseEnter:Connect(function() tw(searchClear,.15,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		searchClear.MouseLeave:Connect(function() tw(searchClear,.15,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)
		searchClear.Activated:Connect(function()
			searchBox.Text=""
			searchBox:ReleaseFocus()
		end)
	end

	function ctx.refreshLang()
		for _,fn in ipairs(ctx.i18n) do fn() end
		ctx.refreshAllBinds()
		if searchBox.Text:gsub("^%s+",""):gsub("%s+$","")~="" then
			applySearch()
		end
	end

	do
		local function isVisibleUnder(obj,stopAt)
			local cur=obj
			while cur and cur~=stopAt do
				if cur:IsA("GuiObject") and not cur.Visible then return false end
				cur=cur.Parent
			end
			return true
		end

		local function hitScrollable(pos)
			local p=pagesHolder.AbsolutePosition
			local s=pagesHolder.AbsoluteSize
			if pos.X<p.X or pos.X>p.X+s.X or pos.Y<p.Y or pos.Y>p.Y+s.Y then return false end
			for _,sc in ipairs(pagesHolder:GetDescendants()) do
				if sc:IsA("ScrollingFrame") and isVisibleUnder(sc,pagesHolder) then
					local sp,ss=sc.AbsolutePosition,sc.AbsoluteSize
					if pos.X>=sp.X and pos.X<=sp.X+ss.X and pos.Y>=sp.Y and pos.Y<=sp.Y+ss.Y then
						if sc.AbsoluteCanvasSize.Y>ss.Y+2 then return true end
					end
				end
			end
			return false
		end

		local function hitResize(pos)
			local p,s=resizeHandle.AbsolutePosition,resizeHandle.AbsoluteSize
			return pos.X>=p.X and pos.X<=p.X+s.X and pos.Y>=p.Y and pos.Y<=p.Y+s.Y
		end

		frame.InputBegan:Connect(function(i)
			if activeDrag then return end
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			if hitResize(i.Position) or ctx.hitBindBtn(i.Position) or hitScrollable(i.Position) then return end
			local startMouse=i.Position
			local startX,startY=menuX,menuY
			ctx.startDrag(i,function(pos)
				local d=pos-startMouse
				local nx=math.floor(startX+d.X+.5)
				local ny=math.floor(startY+d.Y+.5)
				if nx==menuX and ny==menuY then return end
				menuX,menuY=nx,ny
				mainCanvas.Position=UDim2.fromOffset(menuX,menuY)
				syncPopupPos()
			end)
		end)
	end

	close.MouseEnter:Connect(function() tw(close,.16,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
	close.MouseLeave:Connect(function() tw(close,.16,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

	function ctx.setMenuVisible(show)
		if ctx.closing or menuBusy or ctx.menuOpen==show then return end
		menuBusy=true
		ctx.menuOpen=show
		if menuTween then menuTween:Cancel() menuTween=nil end
		if menuBgTween then menuBgTween:Cancel() menuBgTween=nil end
		if not show then
			ctx.stopDrag()
			ctx.closePopup()
			searchBox:ReleaseFocus()
			menuBgTween=tw(menuBackdrop,.18,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			menuTween=tw(mainCanvas,.18,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			menuTween.Completed:Wait()
			if ctx.onion.Parent and not ctx.menuOpen then
				mainCanvas.Visible=false
				menuBackdrop.Visible=false
			end
		else
			menuBackdrop.BackgroundTransparency=1
			menuBackdrop.Visible=true
			mainCanvas.GroupTransparency=1
			mainCanvas.Visible=true
			menuBgTween=tw(menuBackdrop,.22,{BackgroundTransparency=.42},Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			menuTween=tw(mainCanvas,.22,{GroupTransparency=0},Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			menuTween.Completed:Wait()
		end
		menuBusy=false
	end

	topBar.Activated:Connect(function()
		if ctx.closing or menuBusy then return end
		ctx.setMenuVisible(not ctx.menuOpen)
	end)

	function ctx.unloadMenu()
		if ctx.closing or not ctx.onion.Parent then return end
		ctx.closing,menuBusy,ctx.menuOpen=true,true,false
		ctx.bindsCfg.editing=false
		ctx.stopDrag()
		ctx.cancelListening()
		if menuTween then menuTween:Cancel() end
		if menuBgTween then menuBgTween:Cancel() end
		ctx.closePopup()
		searchBox:ReleaseFocus()
		ctx.clearConns(ctx.conns)

		tw(menuBackdrop,.18,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		tw(topBar,.18,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		fadeOutTree(topBar,.18)
		fadeOutTree(ctx.bindHolder,.18)
		tw(mainCanvas,.18,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Wait()

		if _G.notify==ctx.notify then _G.notify=nil end
		if ctx.onion.Parent then ctx.onion:Destroy() end
	end

	close.Activated:Connect(ctx.unloadMenu)
end
