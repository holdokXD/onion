return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,addScrollFade,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.addScrollFade,ctx.fadeOutTree
	local K,C,S,player=ctx.K,ctx.C,ctx.S,ctx.player
	local tr,bindText,rawKey,lowerU=ctx.tr,ctx.bindText,ctx.rawKey,ctx.lowerU
	local Stats=game:GetService("Stats")

	local rgb,c3,v2,ud,u2,u2o,u2s=Color3.fromRGB,Color3.new,Vector2.new,UDim.new,UDim2.new,UDim2.fromOffset,UDim2.fromScale
	local EQ,EQN,EO,EI=Enum.EasingStyle.Quad,Enum.EasingStyle.Quint,Enum.EasingDirection.Out,Enum.EasingDirection.In
	local FB,FS,FM=Enum.Font.GothamBold,Enum.Font.GothamSemibold,Enum.Font.GothamMedium
	local FH,FV,VC,AL,AX,AY,AN=Enum.FillDirection.Horizontal,Enum.FillDirection.Vertical,Enum.VerticalAlignment.Center,Enum.TextXAlignment.Left,Enum.AutomaticSize.X,Enum.AutomaticSize.Y,Enum.AutomaticSize.None
	local COL_DIM,COL_ACT,COL_HOV,COL_LINE=rgb(122,122,130),rgb(236,236,242),rgb(196,196,204),rgb(30,30,34)
	local logoUrl=ctx.opts.Logo or K.LOGO or "https://github.com/holdokXD/onion/blob/main/library/image/logo.png"

	local function vpSize()
		local cam=workspace.CurrentCamera
		return cam and cam.ViewportSize or v2(960,540)
	end
	local function lay(p,dir,gap,va,ha)
		return mk("UIListLayout",p,{FillDirection=dir or FV,Padding=ud(0,gap or 0),VerticalAlignment=va or Enum.VerticalAlignment.Top,HorizontalAlignment=ha or Enum.HorizontalAlignment.Left,SortOrder=Enum.SortOrder.LayoutOrder})
	end
	local function pad(p,t,b,l,r)
		return mk("UIPadding",p,{PaddingTop=ud(0,t or 0),PaddingBottom=ud(0,b or 0),PaddingLeft=ud(0,l or 0),PaddingRight=ud(0,r or 0)})
	end
	local function hovCol(btn,norm,hov,img,cond)
		btn.MouseEnter:Connect(function()
			if cond and not cond() then return end
			tw(btn,.15,{TextColor3=hov},EQ)
			if img then tw(img,.15,{ImageColor3=hov},EQ) end
		end)
		btn.MouseLeave:Connect(function()
			if cond and not cond() then return end
			tw(btn,.15,{TextColor3=norm},EQ)
			if img then tw(img,.15,{ImageColor3=norm},EQ) end
		end)
	end

	ctx.langPicked=false
	local langSyncers={}
	function ctx.setLang(langName,fromUser)
		if langName~="English" and langName~="Русский" then return end
		if fromUser then ctx.langPicked=true end
		ctx.lang=langName
		for i=#langSyncers,1,-1 do
			if not langSyncers[i]() then table.remove(langSyncers,i) end
		end
		if ctx.refreshLang then ctx.refreshLang() end
	end

	ctx.cfgReg["Language"]={
		get=function() return ctx.lang end,
		set=function(v) if v=="English" or v=="Русский" then ctx.setLang(v,false) end end
	}

	function ctx.makeLangToggle(parent,rightOffset,zIndex)
		local zi,isRuInit=zIndex or 8,ctx.lang=="Русский"
		local wrap=mk("Frame",parent,{AnchorPoint=v2(1,.5),Position=u2(1,-(rightOffset or 40),.5,0),Size=u2o(58,22),BackgroundTransparency=1,ZIndex=zi})
		local hl=mk("Frame",wrap,{Position=u2o(isRuInit and 30 or 0,0),Size=u2o(28,22),BackgroundColor3=rgb(22,22,26),BorderSizePixel=0,ZIndex=zi+1})
		round(hl,7)
		round(mk("Frame",hl,{AnchorPoint=v2(.5,1),Position=u2(.5,0,1,-2),Size=u2o(12,2),BackgroundColor3=rgb(225,225,232),BorderSizePixel=0,ZIndex=zi+2}),1)

		local enBtn=mk("TextButton",wrap,{Position=u2o(0,0),Size=u2o(28,22),BackgroundTransparency=1,Text="EN",TextColor3=isRuInit and COL_DIM or COL_ACT,TextSize=10,Font=FB,AutoButtonColor=false,ZIndex=zi+3})
		local ruBtn=mk("TextButton",wrap,{Position=u2o(30,0),Size=u2o(28,22),BackgroundTransparency=1,Text="RU",TextColor3=isRuInit and COL_ACT or COL_DIM,TextSize=10,Font=FB,AutoButtonColor=false,ZIndex=zi+3})

		local hlTw=nil
		table.insert(langSyncers,function()
			if not wrap.Parent then return false end
			local isRu=ctx.lang=="Русский"
			if hlTw then hlTw:Cancel() end
			hlTw=tw(hl,.22,{Position=u2o(isRu and 30 or 0,0)})
			tw(enBtn,.18,{TextColor3=isRu and COL_DIM or COL_ACT},EQ)
			tw(ruBtn,.18,{TextColor3=isRu and COL_ACT or COL_DIM},EQ)
			return true
		end)

		hovCol(enBtn,COL_DIM,COL_HOV,nil,function() return ctx.lang=="Русский" end)
		hovCol(ruBtn,COL_DIM,COL_HOV,nil,function() return ctx.lang~="Русский" end)
		enBtn.Activated:Connect(function() ctx.setLang("English",true) end)
		ruBtn.Activated:Connect(function() ctx.setLang("Русский",true) end)
		return wrap
	end

	local menuW,menuH=500,300
	local menuBackdrop=mk("Frame",ctx.gui,{Name="MenuBackdrop",Size=u2s(1,1),BackgroundColor3=c3(0,0,0),BackgroundTransparency=1,BorderSizePixel=0,Active=false,Visible=false,ZIndex=1})
	ctx.menuBackdrop=menuBackdrop

	local topBar=mk("TextButton",ctx.gui,{Name="TopBar",AnchorPoint=v2(.5,0),Position=u2(.5,0,0,10),Size=u2o(0,32),AutomaticSize=AX,BackgroundColor3=c3(0,0,0),BorderSizePixel=0,Text="",AutoButtonColor=false,Visible=false,ZIndex=20})
	round(topBar,16)
	addSoftGlow(topBar,16,true)
	ctx.topBar=topBar

	local topItems,gameLbl,timeLbl,fpsLbl,msLbl={}
	ctx.topItems,ctx.topBarApplied=topItems,false
	do
		local tc=mk("Frame",topBar,{Size=u2o(0,32),AutomaticSize=AX,BackgroundTransparency=1,ZIndex=21})
		pad(tc,0,0,14,14)
		lay(tc,FH,8,VC)
		mk("TextLabel",tc,{LayoutOrder=1,BackgroundTransparency=1,Size=u2o(0,20),AutomaticSize=AX,Text=K.TITLE,TextColor3=rgb(238,238,242),TextSize=12,Font=FS,ZIndex=22})
		local function addTopItem(key,ord,txt,w)
			local wrap=mk("Frame",tc,{LayoutOrder=ord,BackgroundTransparency=1,Size=u2o(0,20),AutomaticSize=AX,Visible=false,ZIndex=22})
			lay(wrap,FH,8,VC)
			mk("Frame",wrap,{LayoutOrder=1,Size=u2o(1,12),BackgroundColor3=rgb(48,48,52),BorderSizePixel=0,ZIndex=22})
			local t=mk("TextLabel",wrap,{LayoutOrder=2,BackgroundTransparency=1,Size=u2o(w or 0,20),AutomaticSize=w and AN or AX,Text=txt,TextColor3=rgb(185,185,192),TextSize=11,Font=FM,TextXAlignment=w and Enum.TextXAlignment.Center or AL,ZIndex=22})
			topItems[key]={wrap=wrap,lbl=t}
			return t
		end
		gameLbl=addTopItem("Game",2,"...")
		timeLbl=addTopItem("Time",3,"00:00:00",54)
		fpsLbl=addTopItem("FPS",4,"60 FPS",46)
		msLbl=addTopItem("MS",5,"0 ms",42)
	end

	function ctx.applyTopBar(list)
		ctx.topBarApplied=true
		local on={}
		if type(list)=="table" then for _,k in ipairs(list) do on[k]=true end end
		for k,v in pairs(topItems) do v.wrap.Visible=on[k]==true end
	end

	local vp0=vpSize()
	local menuX,menuY=math.floor((vp0.X-(menuW+K.PAD*2))*.5),math.floor((vp0.Y-(menuH+K.PAD*2))*.5)

	local mainCanvas=mk("CanvasGroup",ctx.gui,{Name="MainCanvas",Size=u2o(menuW+K.PAD*2,menuH+K.PAD*2),Position=u2o(menuX,menuY),BackgroundTransparency=1,GroupTransparency=1,Visible=false,ZIndex=2})
	ctx.mainCanvas=mainCanvas

	local frame=mk("Frame",mainCanvas,{Name="Main",Size=u2o(menuW,menuH),Position=u2o(K.PAD,K.PAD),BackgroundColor3=c3(0,0,0),BorderSizePixel=0,Active=true,ZIndex=3})
	round(frame,25)
	addSoftGlow(frame,25,true)
	ctx.frame=frame

	local headerBar=mk("Frame",frame,{Name="HeaderBar",Size=u2(1,0,0,48),BackgroundTransparency=1,ZIndex=8})
	local brandRow=mk("Frame",headerBar,{Position=u2o(12,0),Size=u2o(0,48),AutomaticSize=AX,BackgroundTransparency=1,ZIndex=8})
	lay(brandRow,FH,7,VC)

	local headerLogo=mk("ImageLabel",brandRow,{LayoutOrder=1,BackgroundTransparency=1,Size=u2o(36,36),Image="",ScaleType=Enum.ScaleType.Fit,ZIndex=9})
	round(headerLogo,8)
	if ctx.loadCustomImg and type(logoUrl)=="string" and logoUrl~="" then
		ctx.loadCustomImg(headerLogo,logoUrl,"onion_logo_v1")
	end

	local brandWrap=mk("Frame",brandRow,{LayoutOrder=2,Size=u2o(0,48),AutomaticSize=AX,BackgroundTransparency=1,ZIndex=8})
	lay(brandWrap,FV,1,VC)

	local titleRow=mk("Frame",brandWrap,{LayoutOrder=1,Size=u2o(0,18),AutomaticSize=AX,BackgroundTransparency=1,ZIndex=8})
	lay(titleRow,FH,6,VC)
	mk("TextLabel",titleRow,{LayoutOrder=1,BackgroundTransparency=1,Size=u2o(0,18),AutomaticSize=AX,Text=K.TITLE,TextColor3=rgb(238,238,242),TextSize=13,Font=FB,TextXAlignment=AL,ZIndex=9})

	local verPill=mk("Frame",titleRow,{LayoutOrder=2,Size=u2o(0,15),AutomaticSize=AX,BackgroundColor3=C.BG,BorderSizePixel=0,ZIndex=9})
	round(verPill,5)
	strokeOf(verPill,C.STROKE,1,.15)
	pad(verPill,0,0,5,5)
	mk("TextLabel",verPill,{BackgroundTransparency=1,Size=u2o(0,15),AutomaticSize=AX,Text=K.VER,TextColor3=C.ON,TextSize=9,Font=FS,ZIndex=10})

	local subVal=ctx.opts.Subtitle or K.SUBTITLE or {"Script Hub","Скрипт Хаб"}
	local subLbl=mk("TextLabel",brandWrap,{LayoutOrder=2,BackgroundTransparency=1,Size=u2o(0,13),AutomaticSize=AX,Text=tr(subVal),TextColor3=rgb(115,115,124),TextSize=10,Font=FM,TextXAlignment=AL,ZIndex=9})
	bindText(subLbl,subVal)

	local searchBar,searchBox,searchClear
	do
		searchBar=mk("Frame",headerBar,{Name="SearchBar",AnchorPoint=v2(0,.5),Position=u2(0,188,.5,0),Size=u2(1,-296,0,28),BackgroundColor3=rgb(14,14,17),BorderSizePixel=0,ZIndex=9})
		round(searchBar,10)
		local searchStroke=strokeOf(searchBar,rgb(38,38,44),1,0)
		local searchIcon=mk("ImageLabel",searchBar,{AnchorPoint=v2(0,.5),Position=u2(0,9,.5,0),Size=u2o(12,12),BackgroundTransparency=1,Image=K.SEARCH,ImageColor3=COL_DIM,ScaleType=Enum.ScaleType.Fit,ZIndex=10})

		searchBox=mk("TextBox",searchBar,{Size=u2(1,-48,1,0),Position=u2o(26,0),BackgroundTransparency=1,BorderSizePixel=0,Text="",PlaceholderText="Search...",PlaceholderColor3=rgb(102,102,110),TextColor3=C.TXT,TextSize=11,Font=FM,TextXAlignment=AL,ClearTextOnFocus=false,ZIndex=10})
		bindText(searchBox,"Search...","PlaceholderText")

		searchBox.Focused:Connect(function()
			tw(searchStroke,.16,{Color=rgb(78,78,90)},EQ)
			tw(searchBar,.16,{BackgroundColor3=rgb(19,19,23)},EQ)
			tw(searchIcon,.16,{ImageColor3=COL_HOV},EQ)
		end)
		searchBox.FocusLost:Connect(function()
			tw(searchStroke,.16,{Color=rgb(38,38,44)},EQ)
			tw(searchBar,.16,{BackgroundColor3=rgb(14,14,17)},EQ)
			tw(searchIcon,.16,{ImageColor3=COL_DIM},EQ)
		end)

		searchClear=mk("TextButton",searchBar,{AnchorPoint=v2(1,.5),Position=u2(1,-4,.5,0),Size=u2o(20,20),BackgroundTransparency=1,Text="×",TextColor3=C.SUB,TextSize=16,Font=FB,AutoButtonColor=false,Visible=false,ZIndex=10})

		local function syncSearchPos()
			local leftX=12+math.floor(brandRow.AbsoluteSize.X+.5)+10
			searchBar.Position=u2(0,leftX,.5,0)
			searchBar.Size=u2(1,-(leftX+108),0,28)
		end
		brandRow:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncSearchPos)
		task.defer(syncSearchPos)
	end

	ctx.makeLangToggle(headerBar,40,8)
	local close=mk("TextButton",headerBar,{AnchorPoint=v2(1,.5),Position=u2(1,-10,.5,0),Size=u2o(26,26),BackgroundTransparency=1,Text="×",TextColor3=C.SUB,TextSize=24,Font=FB,AutoButtonColor=false,ZIndex=9})
	hovCol(close,C.SUB,C.TXT)

	mk("Frame",frame,{Size=u2(1,-28,0,1),Position=u2o(14,48),BackgroundColor3=COL_LINE,BorderSizePixel=0,ZIndex=5})

	local resizeHandle=mk("TextButton",frame,{Name="ResizeHandle",Size=u2o(24,24),Position=u2(1,-24,1,-24),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=14})
	local grip1=mk("Frame",resizeHandle,{AnchorPoint=v2(.5,.5),Position=u2o(12,13),Size=u2o(10,1),Rotation=-45,BackgroundColor3=rgb(78,78,84),BorderSizePixel=0,ZIndex=15})
	local grip2=mk("Frame",resizeHandle,{AnchorPoint=v2(.5,.5),Position=u2o(14,15),Size=u2o(6,1),Rotation=-45,BackgroundColor3=rgb(78,78,84),BorderSizePixel=0,ZIndex=15})
	round(grip1,1)
	round(grip2,1)

	local menuGroup=mk("Frame",frame,{Name="MenuGroup",Size=u2s(1,1),BackgroundTransparency=1,ZIndex=3})
	mk("Frame",menuGroup,{Size=u2(0,1,1,-68),Position=u2(1,-126,0,56),BackgroundColor3=COL_LINE,BorderSizePixel=0,ZIndex=4})

	local sidebar=mk("Frame",menuGroup,{Name="Sidebar",Size=u2(0,106,1,-70),Position=u2(1,-116,0,56),BackgroundTransparency=1,ZIndex=4})
	local tabHighlight=mk("Frame",sidebar,{Size=u2(1,0,0,32),BackgroundColor3=rgb(22,22,26),BorderSizePixel=0,Visible=false,ZIndex=5})
	round(tabHighlight,10)
	round(mk("Frame",tabHighlight,{AnchorPoint=v2(1,.5),Position=u2(1,-6,.5,0),Size=u2o(3,16),BackgroundColor3=rgb(225,225,232),BorderSizePixel=0,ZIndex=6}),2)

	local pagesHolder=mk("Frame",menuGroup,{Name="Pages",Size=u2(1,-150,1,-66),Position=u2o(14,54),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=4})
	ctx.pagesHolder=pagesHolder

	local scrolls={}
	pagesHolder.DescendantAdded:Connect(function(d) if d:IsA("ScrollingFrame") then scrolls[d]=true end end)
	pagesHolder.DescendantRemoving:Connect(function(d) scrolls[d]=nil end)

	local emptyPage=mk("Frame",pagesHolder,{Name="EmptyPage",Size=u2s(1,1),BackgroundTransparency=1,Visible=false,ZIndex=5})
	lbl(emptyPage,":(",u2s(1,1),u2(),C.SUB,42,FB,Enum.TextXAlignment.Center,6)

	local popupLayer=mk("Frame",ctx.gui,{Name="PopupLayer",Size=u2s(1,1),BackgroundTransparency=1,Visible=false,ZIndex=40})
	local popupBackdrop=mk("TextButton",popupLayer,{Size=u2s(1,1),BackgroundColor3=c3(0,0,0),BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=40})
	local popupBackCorner=round(popupBackdrop,0)
	local popupCanvas=mk("CanvasGroup",popupLayer,{Name="PopupCanvas",AnchorPoint=v2(.5,.5),Position=u2s(.5,.5),Size=u2o(244+K.PAD*2,250+K.PAD*2),BackgroundTransparency=1,GroupTransparency=1,ZIndex=41})
	local popupCard=mk("Frame",popupCanvas,{AnchorPoint=v2(.5,.5),Position=u2s(.5,.5),Size=u2o(244,250),BackgroundColor3=rgb(13,13,15),BorderSizePixel=0,Active=true,ZIndex=42})
	round(popupCard,18)
	addSoftGlow(popupCard,18,true)
	ctx.popupCard=popupCard

	local popupTitle=lbl(popupCard,"",u2(1,-46,0,28),u2o(14,6),C.TXT,13,FS,nil,43)
	local popupClose=mk("TextButton",popupCard,{Size=u2o(26,26),Position=u2(1,-32,0,7),BackgroundTransparency=1,Text="×",TextColor3=C.SUB,TextSize=22,Font=FB,AutoButtonColor=false,ZIndex=43})
	hovCol(popupClose,C.SUB,C.TXT)
	mk("Frame",popupCard,{Size=u2(1,-24,0,1),Position=u2o(12,38),BackgroundColor3=COL_LINE,BorderSizePixel=0,ZIndex=43})
	local popupBody=mk("Frame",popupCard,{Size=u2(1,-20,1,-58),Position=u2o(10,48),BackgroundTransparency=1,ZIndex=43})

	ctx.menuOpen,ctx.closing=false,false
	local menuBusy,popupOpen,popupAnchored,popupId=false,false,false,0
	local menuTween,menuBgTween,activeDrag,onPopupClose=nil,nil,nil,nil
	local lockedScrolls={}

	local function unlockScrolls()
		for sc,en in pairs(lockedScrolls) do if sc.Parent then sc.ScrollingEnabled=en end end
		table.clear(lockedScrolls)
	end
	function ctx.lockScrolls(obj)
		unlockScrolls()
		while obj do
			if obj:IsA("ScrollingFrame") then lockedScrolls[obj]=obj.ScrollingEnabled obj.ScrollingEnabled=false end
			obj=obj.Parent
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
	function ctx.isDragging() return activeDrag~=nil end

	ctx.regConn(S.UIS.InputChanged:Connect(function(i)
		if not activeDrag then return end
		if activeDrag.input.UserInputType==Enum.UserInputType.Touch then
			if i~=activeDrag.input then return end
		elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
		activeDrag.pos,activeDrag.dirty=i.Position,true
	end))
	ctx.regConn(S.UIS.InputEnded:Connect(function(i)
		if activeDrag and (i==activeDrag.input or (activeDrag.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)) then
			ctx.stopDrag()
		end
	end))
	ctx.regConn(S.UIS.WindowFocusReleased:Connect(ctx.stopDrag))

	task.spawn(function()
		for _=1,5 do
			if not ctx.onion.Parent then return end
			local ok,info=pcall(S.Market.GetProductInfo,S.Market,game.PlaceId)
			if ok and info and type(info.Name)=="string" and info.Name:match("%S") and not info.Name:lower():match("^%s*ugc%s*$") then
				gameLbl.Text=info.Name return
			end
			task.wait(.4)
		end
		if gameLbl.Parent and gameLbl.Text=="..." then gameLbl.Text="Place "..game.PlaceId end
	end)

	task.spawn(function()
		while timeLbl.Parent do
			local s=math.floor(os.clock()-ctx.started)
			timeLbl.Text=string.format("%02d:%02d:%02d",math.floor(s/3600),math.floor(s%3600/60),s%60)
			task.wait(1)
		end
	end)

	local pingItem
	pcall(function() pingItem=Stats.Network.ServerStatsItem["Data Ping"] end)
	local function getPing()
		if pingItem then
			local ok,v=pcall(pingItem.GetValue,pingItem)
			if ok and type(v)=="number" then return math.floor(v+.5) end
		end
		local ok,v=pcall(player.GetNetworkPing,player)
		return ok and type(v)=="number" and math.floor(v*1000+.5) or 0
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
			if ctx.startDrag(i,function(pos) if not target.Parent then ctx.stopDrag() return end onMove(pos) end) then
				ctx.lockScrolls(target)
				onMove(i.Position)
			end
		end)
	end

	local function menuCenter()
		return u2o(menuX+math.floor((menuW+K.PAD*2)*.5),menuY+math.floor((menuH+K.PAD*2)*.5))
	end
	local function syncPopupPos()
		if not (popupOpen and popupAnchored) then return end
		local p=menuCenter()
		popupBackdrop.Size,popupBackdrop.Position,popupCanvas.Position=u2o(menuW,menuH),p,p
	end
	local function applyMenuSize(w,h)
		local vp=vpSize()
		local nw=math.clamp(math.floor(w+.5),K.MIN_W,math.min(K.MAX_W,math.max(K.MIN_W,vp.X-20)))
		local nh=math.clamp(math.floor(h+.5),K.MIN_H,math.min(K.MAX_H,math.max(K.MIN_H,vp.Y-64)))
		if nw==menuW and nh==menuH then return end
		menuW,menuH=nw,nh
		mainCanvas.Size,frame.Size=u2o(menuW+K.PAD*2,menuH+K.PAD*2),u2o(menuW,menuH)
		syncPopupPos()
	end

	do
		local function setGrip(c) tw(grip1,.15,{BackgroundColor3=c},EQ) tw(grip2,.15,{BackgroundColor3=c},EQ) end
		resizeHandle.MouseEnter:Connect(function() setGrip(rgb(175,175,182)) end)
		resizeHandle.MouseLeave:Connect(function() if not activeDrag then setGrip(rgb(78,78,84)) end end)
		resizeHandle.InputBegan:Connect(function(i)
			if activeDrag or (i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch) then return end
			local sm,sw,sh=i.Position,menuW,menuH
			setGrip(rgb(220,220,226))
			ctx.startDrag(i,function(pos) applyMenuSize(sw+pos.X-sm.X,sh+pos.Y-sm.Y) end,function() setGrip(rgb(78,78,84)) end)
		end)
	end

	ctx.cfgReg["MenuSize"]={
		get=function() return {w=menuW,h=menuH} end,
		set=function(t) if type(t)=="table" and tonumber(t.w) and tonumber(t.h) then applyMenuSize(tonumber(t.w),tonumber(t.h)) end end
	}

	function ctx.closePopup()
		if not popupOpen then return end
		popupId+=1
		local id=popupId
		popupOpen,popupAnchored=false,false
		ctx.stopDrag()
		local cb=onPopupClose
		onPopupClose=nil
		if cb then cb() end
		ctx.clearConns(ctx.popupConns)
		ctx.cancelTweens(ctx.popupTweens)
		tw(popupBackdrop,.18,{BackgroundTransparency=1},EQ,EI,ctx.popupTweens)
		tw(popupCanvas,.18,{GroupTransparency=1},EQ,EI,ctx.popupTweens).Completed:Connect(function()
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
		if onPopupClose then local p=onPopupClose onPopupClose=nil p() end
		ctx.clearConns(ctx.popupConns)
		ctx.cancelTweens(ctx.popupTweens)
		local rl=popupCard:FindFirstChild("RenameLayer")
		if rl then rl:Destroy() end
		for _,c in ipairs(popupBody:GetChildren()) do c:Destroy() end
		popupAnchored,onPopupClose=anchored==true,onClose
		popupTitle.Text=tr(title)
		local pw,ph=w or 244,h or 250
		popupCanvas.Size,popupCard.Size=u2o(pw+K.PAD*2,ph+K.PAD*2),u2o(pw,ph)
		if popupAnchored then
			local p=menuCenter()
			popupBackdrop.AnchorPoint,popupBackdrop.Size,popupBackdrop.Position=v2(.5,.5),u2o(menuW,menuH),p
			popupBackCorner.CornerRadius,popupCanvas.Position=ud(0,25),p
		else
			popupBackdrop.AnchorPoint,popupBackdrop.Size,popupBackdrop.Position=v2(0,0),u2s(1,1),u2()
			popupBackCorner.CornerRadius,popupCanvas.Position=ud(0,0),u2s(.5,.5)
		end
		popupBackdrop.BackgroundTransparency,popupCanvas.GroupTransparency,popupLayer.Visible,popupOpen=1,1,true,true
		build(popupBody)
		tw(popupBackdrop,.22,{BackgroundTransparency=popupAnchored and .42 or .35},EQ,EO,ctx.popupTweens)
		tw(popupCanvas,.22,{GroupTransparency=0},EQ,EO,ctx.popupTweens)
	end

	popupBackdrop.Activated:Connect(ctx.closePopup)
	popupClose.Activated:Connect(ctx.closePopup)

	local tabs,tabOrder,tabSeq={},{},0
	local pageTweens,slidingPages,hlTween={},{},nil
	local settingsTab,searchPage,searchEmpty,restoreSearch=nil,nil,nil,nil
	local suppressSearch,lastQuery=false,""
	ctx.tabs,ctx.tabOrder,ctx.activeTab=tabs,tabOrder,nil

	local function stopTween(p)
		if pageTweens[p] then pageTweens[p]:Cancel() pageTweens[p]=nil end
	end
	local function hideOtherPages(keepA,keepB)
		for p in pairs(slidingPages) do
			if p~=keepA and p~=keepB then
				stopTween(p)
				p.Visible,p.Position=false,u2s(0,0)
				slidingPages[p]=nil
			end
		end
	end
	local function clearSearchSilent()
		lastQuery=""
		if searchBox.Text~="" then
			suppressSearch=true
			searchBox.Text=""
			suppressSearch=false
		end
		if restoreSearch then restoreSearch() end
		searchClear.Visible=false
		if searchPage then
			stopTween(searchPage)
			searchPage.Visible,searchPage.Position=false,u2s(0,0)
			slidingPages[searchPage]=nil
		end
		if searchEmpty then searchEmpty.Visible=false end
	end

	local function layoutTabs()
		local anyIcon=false
		for _,t in ipairs(tabOrder) do if t.icon then anyIcon=true break end end
		for i,t in ipairs(tabOrder) do
			t.order=i
			t.btn.Position=u2o(0,(i-1)*38)
			t.txt.Position=u2o(anyIcon and 29 or 4,0)
			t.txt.Size=u2(1,anyIcon and -40 or -14,1,0)
			t.txt.TextXAlignment=anyIcon and AL or Enum.TextXAlignment.Center
		end
		if ctx.activeTab and tabs[ctx.activeTab] then
			tabHighlight.Position=u2o(0,(tabs[ctx.activeTab].order-1)*38)
		end
	end

	function ctx.showEmptyPage()
		clearSearchSilent()
		ctx.closePopup()
		tabSeq+=1
		ctx.activeTab=nil
		hideOtherPages()
		if hlTween then hlTween:Cancel() hlTween=nil end
		tabHighlight.Visible=false
		for _,t in pairs(tabs) do
			t.page.Visible,t.page.Position=false,u2s(0,0)
			tw(t.txt,.18,{TextColor3=COL_DIM},EQ)
			if t.icon then tw(t.icon,.18,{ImageColor3=COL_DIM},EQ) end
		end
		emptyPage.Position,emptyPage.Visible=u2s(0,0),true
	end

	function ctx.selectTab(name)
		local key=rawKey(name)
		if not tabs[key] then ctx.showEmptyPage() return end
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

		if hlTween then hlTween:Cancel() hlTween=nil end
		for k,t in pairs(tabs) do
			local col=(k==key) and COL_ACT or COL_DIM
			tw(t.txt,.18,{TextColor3=col},EQ)
			if t.icon then tw(t.icon,.18,{ImageColor3=col},EQ) end
		end

		local targetPos=u2o(0,(nxt.order-1)*38)
		tabHighlight.Visible=true
		if not prev then
			hideOtherPages(nxt.page)
			tabHighlight.Position,nxt.page.Position,nxt.page.Visible=targetPos,u2s(0,0),true
			slidingPages[nxt.page]=true
			return
		end

		hlTween=tw(tabHighlight,.24,{Position=targetPos},EQN,EO)

		if wasSearching then
			hideOtherPages(nxt.page)
			stopTween(nxt.page)
			slidingPages[nxt.page]=true
			if prev==nxt then
				nxt.page.Position,nxt.page.Visible=u2s(0,0),true
			else
				local dir=nxt.order>prev.order and 1 or -1
				nxt.page.Position,nxt.page.Visible=u2s(0,dir),true
				pageTweens[nxt.page]=tw(nxt.page,.26,{Position=u2s(0,0)},EQN,EO)
			end
			return
		end

		hideOtherPages(prev.page,nxt.page)
		local dir=nxt.order>prev.order and 1 or -1
		stopTween(prev.page)
		stopTween(nxt.page)
		slidingPages[prev.page],slidingPages[nxt.page]=true,true
		prev.page.Visible=true
		if not nxt.page.Visible then nxt.page.Position=u2s(0,dir) end
		nxt.page.Visible=true

		pageTweens[prev.page]=tw(prev.page,.26,{Position=u2s(0,-dir)},EQN,EO)
		local nt=tw(nxt.page,.26,{Position=u2s(0,0)},EQN,EO)
		pageTweens[nxt.page]=nt
		nt.Completed:Connect(function()
			if seq==tabSeq and prev.page~=nxt.page and prev.page.Parent then
				prev.page.Visible,prev.page.Position=false,u2s(0,0)
				slidingPages[prev.page]=nil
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
		local btn=mk("TextButton",sidebar,{Size=u2(1,0,0,32),BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=6})

		local iconImg=nil
		if type(iconSpec)=="string" and iconSpec~="" then
			iconImg=mk("ImageLabel",btn,{AnchorPoint=v2(0,.5),Position=u2(0,8,.5,0),Size=u2o(14,14),BackgroundTransparency=1,Image="",ImageColor3=COL_DIM,ScaleType=Enum.ScaleType.Fit,ZIndex=7})
			ctx.applyIcon(iconImg,iconSpec,"tab_"..key)
		end

		local txtLbl=lbl(btn,tr(name),u2(1,-40,1,0),u2o(29,0),COL_DIM,12,FM,AL,7)
		bindText(txtLbl,name)
		local page=mk("Frame",pagesHolder,{Name=key,Size=u2s(1,1),BackgroundTransparency=1,Visible=false,ZIndex=5})

		btn.MouseEnter:Connect(function()
			if ctx.activeTab~=key then
				tw(txtLbl,.15,{TextColor3=COL_HOV},EQ)
				if iconImg then tw(iconImg,.15,{ImageColor3=COL_HOV},EQ) end
			end
		end)
		btn.MouseLeave:Connect(function()
			if ctx.activeTab~=key then
				tw(txtLbl,.15,{TextColor3=COL_DIM},EQ)
				if iconImg then tw(iconImg,.15,{ImageColor3=COL_DIM},EQ) end
			end
		end)
		btn.Activated:Connect(function() ctx.selectTab(key) end)

		local t={key=key,label=name,order=1,btn=btn,txt=txtLbl,icon=iconImg,page=page}
		tabs[key]=t
		if isSettings then settingsTab=t table.insert(tabOrder,t)
		elseif settingsTab then table.insert(tabOrder,#tabOrder,t)
		else table.insert(tabOrder,t) end
		layoutTabs()
		return page
	end

	local function measureList(container,list)
		local sum,cnt=0,0
		for _,c in ipairs(container:GetChildren()) do
			if c:IsA("GuiObject") and c.Visible then
				sum+=math.max(c.Size.Y.Offset,c.AbsoluteSize.Y)
				cnt+=1
			end
		end
		if cnt>1 then sum+=(cnt-1)*list.Padding.Offset end
		return math.max(list.AbsoluteContentSize.Y,sum)
	end

	function ctx.createColumns(page,noReg)
		local tabObj=tabs[page.Name]
		local tabLabel=tabObj and tabObj.label or page.Name

		local mainSc=mk("ScrollingFrame",page,{Size=u2s(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,AutomaticCanvasSize=AY,CanvasSize=u2(),ScrollingDirection=Enum.ScrollingDirection.Y,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,ZIndex=5})
		pad(mainSc,3,6,2,2)
		lay(mainSc,FV,8)
		addScrollFade(mainSc,c3(0,0,0),12,13)

		local colsRow=mk("Frame",mainSc,{LayoutOrder=0,Size=u2(1,0,0,0),BackgroundTransparency=1,Visible=false,ZIndex=5})
		local function makeCol(pos)
			local f=mk("Frame",colsRow,{Size=u2(.5,-4,0,0),Position=pos,BackgroundTransparency=1,ZIndex=5})
			return f,lay(f,FV,8)
		end
		local left,leftList=makeCol(u2o(0,0))
		local right,rightList=makeCol(u2(.5,4,0,0))

		local function syncCols()
			local lh,rh=measureList(left,leftList),measureList(right,rightList)
			local mh=math.max(lh,rh)
			left.Size,right.Size,colsRow.Size,colsRow.Visible=u2(.5,-4,0,lh),u2(.5,-4,0,rh),u2(1,0,0,mh),mh>0
		end
		leftList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCols)
		rightList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCols)

		local emptyLbl=not noReg and lbl(page,":(",u2s(1,1),u2(),C.SUB,42,FB,Enum.TextXAlignment.Center,6) or nil
		if emptyLbl then
			local function updateEmpty()
				for _,c in ipairs(mainSc:GetChildren()) do
					if c:IsA("Frame") and c~=colsRow and c.Visible then emptyLbl.Visible=false return end
				end
				for _,col in ipairs({left,right}) do
					for _,c in ipairs(col:GetChildren()) do
						if c:IsA("Frame") and c.Visible then emptyLbl.Visible=false return end
					end
				end
				emptyLbl.Visible=true
			end
			for _,p in ipairs({mainSc,left,right}) do
				p.ChildAdded:Connect(updateEmpty)
				p.ChildRemoved:Connect(updateEmpty)
			end
			updateEmpty()
		end

		local rowOrd,secRefresh=0,{}
		local function resetOrd()
			rowOrd=0
			colsRow.LayoutOrder=0
			table.clear(secRefresh)
			left.Size,right.Size,colsRow.Size,colsRow.Visible=u2(.5,-4,0,0),u2(.5,-4,0,0),u2(1,0,0,0),false
		end

		local function addSection(col,title,rawTitle)
			local open,hdrH,secName,ord=true,28,title or "Section",0
			if col==mainSc then rowOrd+=1 ord=rowOrd
			elseif colsRow.LayoutOrder==0 then rowOrd+=1 colsRow.LayoutOrder=rowOrd end

			local box=mk("Frame",col,{LayoutOrder=ord,Size=u2(1,0,0,hdrH+16),BackgroundColor3=rgb(11,11,13),BorderSizePixel=0,ClipsDescendants=true,ZIndex=5})
			round(box,16)
			strokeOf(box,rgb(30,30,35))

			local hdr=mk("TextButton",box,{Size=u2(1,0,0,hdrH),BackgroundTransparency=1,BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=6})
			local titleL=lbl(hdr,rawTitle and tostring(secName) or tr(secName),u2(1,-34,0,18),u2o(10,5),C.SUB,11,FS,nil,7)
			if not rawTitle then bindText(titleL,secName) end
			local arrow=lbl(hdr,"›",u2o(18,18),u2(1,-24,0,5),C.SUB,16,FB,Enum.TextXAlignment.Center,7)
			arrow.Rotation=90

			local line=mk("Frame",box,{Size=u2(1,-20,0,1),Position=u2o(10,hdrH-1),BackgroundColor3=rgb(26,26,30),BorderSizePixel=0,ZIndex=6})
			local body=mk("Frame",box,{Size=u2(1,0,0,16),Position=u2o(0,hdrH),BackgroundTransparency=1,ZIndex=6})
			pad(body,8,8,8,8)
			local list=lay(body,FV,K.EL_PAD)

			local boxTw=nil
			local function refresh(anim)
				local ch=measureList(body,list)+16
				body.Size=u2(1,0,0,ch)
				local ts=u2(1,0,0,open and (hdrH+ch) or hdrH)
				if boxTw then boxTw:Cancel() boxTw=nil end
				if anim then
					boxTw=tw(box,.24,{Size=ts})
					tw(arrow,.2,{Rotation=open and 90 or 0},EQ)
					tw(line,.18,{BackgroundTransparency=open and 0 or 1},EQ)
				else
					box.Size,arrow.Rotation,line.BackgroundTransparency=ts,open and 90 or 0,open and 0 or 1
				end
			end

			hdr.Activated:Connect(function() open=not open refresh(true) end)
			list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() if open then refresh(false) end end)
			task.defer(refresh,false)

			secRefresh[body]=refresh
			if not noReg then ctx.secMeta[body]={tab=tabLabel,sec=secName,full=(col==mainSc)} end
			return body
		end

		return left,right,addSection,mainSc,resetOrd,syncCols,secRefresh
	end

	local applySearch
	do
		searchPage=mk("Frame",pagesHolder,{Name="SearchPage",Size=u2s(1,1),BackgroundTransparency=1,Visible=false,ZIndex=7})
		local searchLeft,searchRight,searchSec,searchSc,resetSearchOrd,syncSearchCols,searchRefresh=ctx.createColumns(searchPage,true)
		searchEmpty=lbl(searchPage,":(",u2s(1,1),u2(),C.SUB,42,FB,Enum.TextXAlignment.Center,8)
		searchEmpty.Visible=false
		local searchBoxes={}

		restoreSearch=function()
			for _,it in ipairs(ctx.movedItems) do
				local tp=it.parent or it.body
				if it.obj and it.obj.Parent and tp and tp.Parent then
					if it.size then it.obj.Size=it.size end
					it.obj.LayoutOrder,it.obj.Parent=it.order,tp
				end
			end
			table.clear(ctx.movedItems)
			for _,b in ipairs(searchBoxes) do if b and b.Parent then b:Destroy() end end
			table.clear(searchBoxes)
			resetSearchOrd()
			searchSc.CanvasPosition=v2(0,0)
		end

		local function lockOrders(parent)
			local items,seen,fix={},{},false
			for idx,c in ipairs(parent:GetChildren()) do
				if c:IsA("GuiObject") then
					local o=c.LayoutOrder
					if seen[o] then fix=true end
					seen[o]=true
					table.insert(items,{o=c,ord=o,i=idx})
				end
			end
			if not fix then return end
			table.sort(items,function(a,b)
				if a.ord~=b.ord then return a.ord<b.ord end
				return a.i<b.i
			end)
			for i,v in ipairs(items) do v.o.LayoutOrder=i end
		end

		local function matchLang(val,q) return val~=nil and lowerU(tr(val)):find(q,1,true)~=nil end

		local function hasText(obj,q)
			local function chk(d)
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					return d.Visible and d.Text~="" and (not q or lowerU(d.Text):find(q,1,true)~=nil)
				elseif d:IsA("TextBox") then
					if not d.Visible then return false end
					if d.Text~="" and (not q or lowerU(d.Text):find(q,1,true)) then return true end
					return d.PlaceholderText~="" and (not q or lowerU(d.PlaceholderText):find(q,1,true)~=nil)
				end
				return false
			end
			if chk(obj) then return true end
			for _,d in ipairs(obj:GetDescendants()) do if chk(d) then return true end end
			return false
		end

		local function isSearchable(obj)
			local s=obj.Size
			if s.Y.Scale>0 or (s.X.Scale==0 and s.X.Offset<=4) or (s.Y.Scale==0 and s.Y.Offset<=4 and obj.AutomaticSize==AN) then return false end
			return hasText(obj)
		end

		local function isPureContainer(obj)
			if not obj:IsA("Frame") or obj.BackgroundTransparency<.99 or obj:FindFirstChildOfClass("UIStroke") then return false end
			local hasLay=obj:FindFirstChildOfClass("UIListLayout")~=nil or obj:FindFirstChildOfClass("UIGridLayout")~=nil
			for _,c in ipairs(obj:GetChildren()) do
				if c:IsA("TextLabel") or c:IsA("TextBox") or c:IsA("ImageLabel") then return false end
				if not hasLay and c:IsA("Frame") and (c:FindFirstChildOfClass("UIListLayout") or c:FindFirstChildOfClass("UIGridLayout")) then hasLay=true end
			end
			return hasLay
		end

		local function isFullObj(obj)
			while obj and obj~=pagesHolder do
				local m=ctx.secMeta[obj]
				if m and m.full then return true end
				obj=obj.Parent
			end
			return false
		end

		applySearch=function(force)
			if suppressSearch then return end
			local raw=searchBox.Text:gsub("^%s+",""):gsub("%s+$","")
			if not force and raw==lastQuery then return end
			lastQuery=raw
			restoreSearch()
			searchClear.Visible=raw~=""
			if raw=="" then
				hideOtherPages()
				searchPage.Visible,searchPage.Position,searchEmpty.Visible=false,u2s(0,0),false
				local target=ctx.activeTab and tabs[ctx.activeTab] and tabs[ctx.activeTab].page or emptyPage
				emptyPage.Visible=(target==emptyPage)
				stopTween(target)
				target.Position,target.Visible=u2s(0,0),true
				return
			end

			ctx.closePopup()
			emptyPage.Visible=false
			local q=lowerU(raw)
			hideOtherPages(searchPage)
			for _,t in pairs(tabs) do t.page.Visible,t.page.Position=false,u2s(0,0) end

			local groups,groupOrder,regObjs,regAnc,pickedObjs={},{},{},{},{}
			local function addMatch(obj,tabVal,secVal)
				if not (obj and obj.Parent) or pickedObjs[obj] then return end
				pickedObjs[obj]=true
				local key=tr(tabVal).." · "..tr(secVal)
				local g=groups[key]
				if not g then g={items={},full=false} groups[key]=g table.insert(groupOrder,key) end
				if isFullObj(obj) then g.full=true end
				table.insert(g.items,obj)
			end

			for _,it in ipairs(ctx.searchReg) do
				if it.obj and it.obj.Parent then
					regObjs[it.obj]=true
					local cur=it.obj.Parent
					while cur and cur~=pagesHolder do
						regAnc[cur]=true
						cur=cur.Parent
					end
					if matchLang(it.name,q) or matchLang(it.sec,q) or matchLang(it.tab,q) or hasText(it.obj,q) then
						addMatch(it.obj,it.tab,it.sec)
					end
				end
			end

			local function scan(cont,meta,secMatch)
				for _,child in ipairs(cont:GetChildren()) do
					if child:IsA("GuiObject") and child.Visible and not regObjs[child] and not pickedObjs[child] then
						if regAnc[child] or isPureContainer(child) then scan(child,meta,secMatch)
						elseif isSearchable(child) and (secMatch or hasText(child,q)) then addMatch(child,meta.tab,meta.sec) end
					end
				end
			end

			for body,meta in pairs(ctx.secMeta) do
				if body and body.Parent and not body:IsDescendantOf(searchPage) then
					scan(body,meta,matchLang(meta.sec,q) or matchLang(meta.tab,q))
				end
			end

			local function hasPickedAnc(obj)
				local cur=obj.Parent
				while cur and cur~=pagesHolder do
					if pickedObjs[cur] then return true end
					cur=cur.Parent
				end
				return false
			end

			local colIdx=0
			for _,key in ipairs(groupOrder) do
				local g,list=groups[key],{}
				for _,obj in ipairs(g.items) do
					if obj and obj.Parent and not hasPickedAnc(obj) then table.insert(list,obj) end
				end
				if #list>0 then
					local col
					if g.full then col=searchSc else colIdx+=1 col=(colIdx%2==1) and searchLeft or searchRight end
					local body=searchSec(col,key,true)
					if body and body.Parent then table.insert(searchBoxes,body.Parent) end
					for idx,obj in ipairs(list) do
						local op=obj.Parent
						if op then
							lockOrders(op)
							local origSz=obj.Size
							table.insert(ctx.movedItems,{obj=obj,parent=op,order=obj.LayoutOrder,size=origSz})
							if origSz.X.Scale<1 or origSz.X.Offset~=0 then obj.Size=u2(1,0,origSz.Y.Scale,origSz.Y.Offset) end
							obj.LayoutOrder,obj.Parent=idx,body
						end
					end
					if searchRefresh[body] then searchRefresh[body](false) end
				end
			end

			syncSearchCols()
			searchEmpty.Visible=#searchBoxes==0
			stopTween(searchPage)
			searchPage.Position,searchPage.Visible=u2s(0,0),true
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(function() applySearch(false) end)
		hovCol(searchClear,C.SUB,C.TXT)
		searchClear.Activated:Connect(function() searchBox.Text="" searchBox:ReleaseFocus() end)
	end

	function ctx.refreshLang()
		for _,fn in ipairs(ctx.i18n) do fn() end
		ctx.refreshAllBinds()
		if searchBox.Text:gsub("^%s+",""):gsub("%s+$","")~="" then applySearch(true) end
	end

	do
		local function isVisUnder(obj,stopAt)
			while obj and obj~=stopAt do
				if obj:IsA("GuiObject") and not obj.Visible then return false end
				obj=obj.Parent
			end
			return true
		end
		local function hitScroll(pos)
			local p,s=pagesHolder.AbsolutePosition,pagesHolder.AbsoluteSize
			if pos.X<p.X or pos.X>p.X+s.X or pos.Y<p.Y or pos.Y>p.Y+s.Y then return false end
			for sc in pairs(scrolls) do
				if sc.Parent and isVisUnder(sc,pagesHolder) then
					local sp,ss=sc.AbsolutePosition,sc.AbsoluteSize
					if pos.X>=sp.X and pos.X<=sp.X+ss.X and pos.Y>=sp.Y and pos.Y<=sp.Y+ss.Y and sc.AbsoluteCanvasSize.Y>ss.Y+2 then return true end
				end
			end
			return false
		end
		local function hitResize(pos)
			local p,s=resizeHandle.AbsolutePosition,resizeHandle.AbsoluteSize
			return pos.X>=p.X and pos.X<=p.X+s.X and pos.Y>=p.Y and pos.Y<=p.Y+s.Y
		end

		frame.InputBegan:Connect(function(i)
			if activeDrag or (i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch) then return end
			if hitResize(i.Position) or ctx.hitBindBtn(i.Position) or hitScroll(i.Position) then return end
			local sm,sx,sy=i.Position,menuX,menuY
			ctx.startDrag(i,function(pos)
				local nx,ny=math.floor(sx+pos.X-sm.X+.5),math.floor(sy+pos.Y-sm.Y+.5)
				if nx==menuX and ny==menuY then return end
				menuX,menuY=nx,ny
				mainCanvas.Position=u2o(menuX,menuY)
				syncPopupPos()
			end)
		end)
	end

	function ctx.setMenuVisible(show)
		if ctx.closing or menuBusy or ctx.menuOpen==show then return end
		menuBusy,ctx.menuOpen=true,show
		if menuTween then menuTween:Cancel() menuTween=nil end
		if menuBgTween then menuBgTween:Cancel() menuBgTween=nil end
		if not show then
			ctx.stopDrag()
			ctx.closePopup()
			searchBox:ReleaseFocus()
			menuBgTween=tw(menuBackdrop,.18,{BackgroundTransparency=1},EQ,EI)
			menuTween=tw(mainCanvas,.18,{GroupTransparency=1},EQ,EI)
			menuTween.Completed:Wait()
			if ctx.onion.Parent and not ctx.menuOpen then mainCanvas.Visible,menuBackdrop.Visible=false,false end
		else
			menuBackdrop.BackgroundTransparency,menuBackdrop.Visible,mainCanvas.GroupTransparency,mainCanvas.Visible=1,true,1,true
			menuBgTween=tw(menuBackdrop,.22,{BackgroundTransparency=.42},EQ,EO)
			menuTween=tw(mainCanvas,.22,{GroupTransparency=0},EQ,EO)
			menuTween.Completed:Wait()
		end
		menuBusy=false
	end

	topBar.Activated:Connect(function() if not (ctx.closing or menuBusy) then ctx.setMenuVisible(not ctx.menuOpen) end end)

	function ctx.unloadMenu()
		if ctx.closing or not ctx.onion.Parent then return end
		ctx.closing,menuBusy,ctx.menuOpen,ctx.bindsCfg.editing=true,true,false,false
		ctx.stopDrag()
		ctx.cancelListening()
		if menuTween then menuTween:Cancel() end
		if menuBgTween then menuBgTween:Cancel() end
		ctx.closePopup()
		searchBox:ReleaseFocus()
		ctx.clearConns(ctx.conns)
		tw(menuBackdrop,.18,{BackgroundTransparency=1},EQ,EI)
		tw(topBar,.18,{BackgroundTransparency=1},EQ,EI)
		fadeOutTree(topBar,.18)
		fadeOutTree(ctx.bindHolder,.18)
		tw(mainCanvas,.18,{GroupTransparency=1},EQ,EI).Completed:Wait()
		if _G.notify==ctx.notify then _G.notify=nil end
		if ctx.onion.Parent then ctx.onion:Destroy() end
	end

	close.Activated:Connect(ctx.unloadMenu)
end
