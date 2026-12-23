return function(ctx)
	local mk,tw,round,strokeOf,lbl,addScrollFade,attachButtonSheen,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.lbl,ctx.addScrollFade,ctx.attachButtonSheen,ctx.fadeOutTree
	local K,C,S=ctx.K,ctx.C,ctx.S
	local tr,bindText=ctx.tr,ctx.bindText
	local vec2,udim2,rgb=Vector2.new,UDim2.new,Color3.fromRGB
	local cos,sin,atan2,deg,clamp,floor=math.cos,math.sin,math.atan2,math.deg,math.clamp,math.floor

	local SHORT_SOCIAL={
		telegram="Telegram",
		youtube="YouTube",
		discord="Discord",
		vk="VK",
		tiktok="TikTok",
		github="GitHub"
	}

	local function getSocialName(s)
		if s.shortTitle then return s.shortTitle end
		local k=type(s.key)=="string" and s.key:lower() or ""
		if SHORT_SOCIAL[k] then return SHORT_SOCIAL[k] end
		local t=tostring(s.title or s.handle or "")
		local tl=t:lower()
		if tl:find("telegram") then return "Telegram" end
		if tl:find("youtube") then return "YouTube" end
		if tl:find("discord") then return "Discord" end
		return t
	end

	local function attachParticles(parentContainer,baseZIndex)
		local NUM_NODES,MAX_DIST,MAX_LINES=60,140,150
		local nodes,linesPool,rng={},{},Random.new()
		baseZIndex=baseZIndex or parentContainer.ZIndex

		local lastW,lastH=parentContainer.AbsoluteSize.X,parentContainer.AbsoluteSize.Y
		if lastW<=0 or lastH<=0 then
			local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vec2(1280,720)
			lastW,lastH=vp.X,vp.Y
		end

		for i=1,NUM_NODES do
			local sz=rng:NextInteger(2,3)
			local dot=mk("Frame",parentContainer,{
				Size=udim2(0,sz,0,sz),
				AnchorPoint=vec2(.5,.5),
				BackgroundColor3=rgb(245,248,255),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Active=false,
				ZIndex=baseZIndex+1
			})
			mk("UICorner",dot,{CornerRadius=UDim.new(1,0)})
			local speed,angle=rng:NextNumber(12,26),rng:NextNumber(0,math.pi*2)
			nodes[i]={
				frame=dot,
				x=rng:NextNumber(0,lastW),
				y=rng:NextNumber(0,lastH),
				vx=cos(angle)*speed,
				vy=sin(angle)*speed,
				alpha=rng:NextNumber(.35,.72)
			}
		end

		for i=1,MAX_LINES do
			linesPool[i]=mk("Frame",parentContainer,{
				AnchorPoint=vec2(.5,.5),
				BackgroundColor3=rgb(215,225,255),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Active=false,
				Visible=false,
				ZIndex=baseZIndex
			})
		end

		local globalFade,isDestroyed,conn=1,false,nil
		conn=S.RS.RenderStepped:Connect(function(dt)
			if isDestroyed or not parentContainer.Parent then
				if conn then conn:Disconnect() end
				return
			end
			dt=math.min(dt,0.05)
			local w,h=parentContainer.AbsoluteSize.X,parentContainer.AbsoluteSize.Y
			if w<=0 or h<=0 then return end

			if w~=lastW or h~=lastH then
				local sx,sy=w/lastW,h/lastH
				for i=1,NUM_NODES do
					local n=nodes[i]
					n.x=clamp(n.x*sx,0,w)
					n.y=clamp(n.y*sy,0,h)
				end
				lastW,lastH=w,h
			end

			for i=1,NUM_NODES do
				local n=nodes[i]
				local nx,ny=n.x+n.vx*dt,n.y+n.vy*dt
				if nx<=0 then
					nx=0
					n.vx=math.abs(n.vx)
				elseif nx>=w then
					nx=w
					n.vx=-math.abs(n.vx)
				end
				if ny<=0 then
					ny=0
					n.vy=math.abs(n.vy)
				elseif ny>=h then
					ny=h
					n.vy=-math.abs(n.vy)
				end
				n.x,n.y=nx,ny
				n.frame.Position=udim2(0,floor(nx+.5),0,floor(ny+.5))
				n.frame.BackgroundTransparency=1-(n.alpha*globalFade)
			end

			local lineIdx=0
			local maxDistSq=MAX_DIST*MAX_DIST
			for i=1,NUM_NODES do
				local n1=nodes[i]
				local x1,y1=n1.x,n1.y
				for j=i+1,NUM_NODES do
					if lineIdx>=MAX_LINES then break end
					local n2=nodes[j]
					local dx,dy=n2.x-x1,n2.y-y1
					local distSq=dx*dx+dy*dy
					if distSq>16 and distSq<maxDistSq then
						local dist=math.sqrt(distSq)
						lineIdx+=1
						local line=linesPool[lineIdx]
						line.Size=udim2(0,floor(dist+.5),0,1)
						line.Position=udim2(0,floor((x1+n2.x)*.5+.5),0,floor((y1+n2.y)*.5+.5))
						line.Rotation=deg(atan2(dy,dx))
						line.BackgroundTransparency=1-((1-(dist/MAX_DIST))*.32*globalFade)
						line.Visible=true
					end
				end
				if lineIdx>=MAX_LINES then break end
			end
			for k=lineIdx+1,MAX_LINES do
				local line=linesPool[k]
				if line.Visible then line.Visible=false end
			end
		end)

		return {
			setFade=function(v) globalFade=clamp(v,0,1) end,
			destroy=function()
				isDestroyed=true
				if conn then conn:Disconnect() end
				for _,n in ipairs(nodes) do if n.frame then n.frame:Destroy() end end
				for _,l in ipairs(linesPool) do if l then l:Destroy() end end
				nodes,linesPool={},{}
			end
		}
	end

	function ctx.showWelcome(wOpts,onDone)
		wOpts=type(wOpts)=="table" and wOpts or {}

		local welcomeGui=mk("ScreenGui",ctx.onion,{
			Name="OnionWelcome",
			IgnoreGuiInset=true,
			ResetOnSpawn=false,
			DisplayOrder=999999999,
			ZIndexBehavior=Enum.ZIndexBehavior.Sibling
		})

		local backdrop=mk("Frame",welcomeGui,{
			Size=UDim2.fromScale(1,1),
			BackgroundColor3=Color3.new(0,0,0),
			BackgroundTransparency=0,
			BorderSizePixel=0,
			Active=true,
			ZIndex=1
		})

		local particles=wOpts.Particles~=false and attachParticles(backdrop,2) or nil

		local uiLayer=mk("Frame",backdrop,{
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			ZIndex=10
		})

		-- Top-right floating controls (EN/RU + Close)
		local topControls=mk("Frame",uiLayer,{
			AnchorPoint=vec2(1,0),
			Position=UDim2.new(1,-20,0,18),
			Size=UDim2.fromOffset(110,28),
			BackgroundTransparency=1,
			ZIndex=12
		})

		local langWrap=mk("Frame",topControls,{
			AnchorPoint=vec2(0,.5),
			Position=UDim2.new(0,0,.5,0),
			Size=UDim2.fromOffset(74,26),
			BackgroundColor3=rgb(16,16,20),
			BackgroundTransparency=.35,
			BorderSizePixel=0,
			ZIndex=13
		})
		round(langWrap,13)
		strokeOf(langWrap,rgb(46,46,56),1,.4)

		local langInd=mk("Frame",langWrap,{
			Position=ctx.lang=="Русский" and UDim2.fromOffset(38,3) or UDim2.fromOffset(3,3),
			Size=UDim2.fromOffset(33,20),
			BackgroundColor3=rgb(42,42,50),
			BorderSizePixel=0,
			ZIndex=14
		})
		round(langInd,10)

		local enBtn=mk("TextButton",langWrap,{
			Size=UDim2.fromOffset(36,26),
			Position=UDim2.fromOffset(1,0),
			BackgroundTransparency=1,
			Text="EN",
			TextColor3=ctx.lang=="Русский" and C.SUB or C.TXT,
			TextSize=10,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=15
		})

		local ruBtn=mk("TextButton",langWrap,{
			Size=UDim2.fromOffset(36,26),
			Position=UDim2.fromOffset(37,0),
			BackgroundTransparency=1,
			Text="RU",
			TextColor3=ctx.lang=="Русский" and C.TXT or C.SUB,
			TextSize=10,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=15
		})

		local pickedLang=nil
		local function pickLang(langName)
			pickedLang=langName
			ctx.lang=langName
			local isRu=langName=="Русский"
			tw(langInd,.2,{Position=isRu and UDim2.fromOffset(38,3) or UDim2.fromOffset(3,3)})
			tw(enBtn,.18,{TextColor3=isRu and C.SUB or C.TXT},Enum.EasingStyle.Quad)
			tw(ruBtn,.18,{TextColor3=isRu and C.TXT or C.SUB},Enum.EasingStyle.Quad)
			if ctx.setLang then
				ctx.setLang(langName)
			elseif ctx.refreshLang then
				ctx.refreshLang()
			end
		end

		enBtn.Activated:Connect(function() pickLang("English") end)
		ruBtn.Activated:Connect(function() pickLang("Русский") end)

		local closeBtn=mk("TextButton",topControls,{
			AnchorPoint=vec2(1,.5),
			Position=UDim2.new(1,0,.5,0),
			Size=UDim2.fromOffset(26,26),
			BackgroundColor3=rgb(16,16,20),
			BackgroundTransparency=.35,
			Text="×",
			TextColor3=C.SUB,
			TextSize=20,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=13
		})
		round(closeBtn,13)
		strokeOf(closeBtn,rgb(46,46,56),1,.4)
		closeBtn.MouseEnter:Connect(function() tw(closeBtn,.15,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		closeBtn.MouseLeave:Connect(function() tw(closeBtn,.15,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

		-- Center floating stack (crisp, no CanvasGroup blur)
		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vec2(960,540)
		local stackW=math.min(380,math.max(300,vp.X-36))

		local centerStack=mk("Frame",uiLayer,{
			AnchorPoint=vec2(.5,.5),
			Position=UDim2.fromScale(.5,.5),
			Size=UDim2.fromOffset(stackW,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=11
		})
		mk("UIListLayout",centerStack,{
			HorizontalAlignment=Enum.HorizontalAlignment.Center,
			Padding=UDim.new(0,14),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		-- 1. Hero Title + Version
		local heroWrap=mk("Frame",centerStack,{
			LayoutOrder=1,
			Size=UDim2.new(1,0,0,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",heroWrap,{
			HorizontalAlignment=Enum.HorizontalAlignment.Center,
			Padding=UDim.new(0,6),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		local titleRow=mk("Frame",heroWrap,{
			LayoutOrder=1,
			Size=UDim2.fromOffset(0,30),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",titleRow,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,9),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		mk("TextLabel",titleRow,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,30),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=wOpts.Title or K.TITLE,
			TextColor3=rgb(245,245,250),
			TextSize=24,
			Font=Enum.Font.GothamBold,
			ZIndex=13
		})

		local verPill=mk("Frame",titleRow,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(0,20),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundColor3=rgb(18,34,24),
			BackgroundTransparency=.2,
			BorderSizePixel=0,
			ZIndex=13
		})
		round(verPill,10)
		strokeOf(verPill,C.ON,1,.55)
		mk("UIPadding",verPill,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
		mk("TextLabel",verPill,{
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,20),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=K.VER,
			TextColor3=C.ON,
			TextSize=10,
			Font=Enum.Font.GothamBold,
			ZIndex=14
		})

		local divider=mk("Frame",heroWrap,{
			LayoutOrder=2,
			Size=UDim2.new(.72,0,0,1),
			BackgroundColor3=rgb(180,180,195),
			BackgroundTransparency=.6,
			BorderSizePixel=0,
			ZIndex=12
		})
		mk("UIGradient",divider,{
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),
				NumberSequenceKeypoint.new(.5,0),
				NumberSequenceKeypoint.new(1,1)
			})
		})

		local doneFlag=false
		local function finishWelcome()
			if doneFlag then return end
			doneFlag=true
			fadeOutTree(uiLayer,.24)
			tw(backdrop,.3,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.spawn(function()
				local t0=os.clock()
				while os.clock()-t0<.26 do
					if particles then particles.setFade(1-(os.clock()-t0)/.26) end
					task.wait()
				end
				if particles then particles.destroy() end
				if welcomeGui.Parent then welcomeGui:Destroy() end
				if onDone then onDone(pickedLang) end
			end)
		end

		closeBtn.Activated:Connect(function()
			if doneFlag then return end
			doneFlag=true
			if particles then particles.destroy() end
			if welcomeGui.Parent then welcomeGui:Destroy() end
			if ctx.unloadMenu then ctx.unloadMenu() end
		end)

		-- 2. Auth / Key System OR Launch
		local keyOn=wOpts.KeySystem==true
		local authWrap=mk("Frame",centerStack,{
			LayoutOrder=2,
			Size=UDim2.new(1,0,0,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",authWrap,{
			HorizontalAlignment=Enum.HorizontalAlignment.Center,
			Padding=UDim.new(0,8),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		if not keyOn then
			local launchBtn=mk("TextButton",authWrap,{
				LayoutOrder=1,
				Size=UDim2.new(.72,0,0,38),
				BackgroundColor3=rgb(18,18,22),
				BackgroundTransparency=.25,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(launchBtn,11)
			local lStroke=strokeOf(launchBtn,rgb(58,58,70),1,.3)
			attachButtonSheen(launchBtn,11)
			launchBtn.MouseEnter:Connect(function() tw(lStroke,.15,{Color=rgb(110,110,128),Transparency=.15},Enum.EasingStyle.Quad) end)
			launchBtn.MouseLeave:Connect(function() tw(lStroke,.15,{Color=rgb(58,58,70),Transparency=.3},Enum.EasingStyle.Quad) end)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,12,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local idleBg=rgb(15,15,19)
			local idleStroke=rgb(52,52,62)

			local inputWrap=mk("Frame",authWrap,{
				LayoutOrder=1,
				Size=UDim2.new(1,0,0,38),
				BackgroundColor3=idleBg,
				BackgroundTransparency=.32,
				BorderSizePixel=0,
				ZIndex=13
			})
			round(inputWrap,11)
			local inputStroke=strokeOf(inputWrap,idleStroke,1,.35)

			local keyFile=K.CFG_DIR.."/_key.txt"
			local savedKey=""
			if wOpts.SaveKey~=false and ctx.hasFS and isfile(keyFile) then
				local ok,data=pcall(readfile,keyFile)
				if ok and type(data)=="string" then
					savedKey=data:gsub("^%s+",""):gsub("%s+$","")
				end
			end

			local keyBox=mk("TextBox",inputWrap,{
				Position=UDim2.fromOffset(14,0),
				Size=UDim2.new(1,-28,1,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text=savedKey,
				PlaceholderText=tr({"Enter key...","Введите ключ..."}),
				PlaceholderColor3=rgb(115,115,126),
				TextColor3=rgb(240,240,245),
				TextSize=12,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Center,
				ClearTextOnFocus=false,
				ZIndex=14
			})
			bindText(keyBox,{"Enter key...","Введите ключ..."},"PlaceholderText")

			local keyState="idle"
			keyBox.Focused:Connect(function()
				if keyState=="idle" then
					tw(inputStroke,.16,{Color=rgb(110,110,130),Transparency=.1},Enum.EasingStyle.Quad)
				end
			end)
			keyBox.FocusLost:Connect(function()
				if keyState=="idle" then
					tw(inputStroke,.16,{Color=idleStroke,Transparency=.35},Enum.EasingStyle.Quad)
				end
			end)

			local hasGetKey=type(wOpts.KeyUrl)=="string" and wOpts.KeyUrl~=""
			local btnsRow=mk("Frame",authWrap,{
				LayoutOrder=2,
				Size=UDim2.new(1,0,0,36),
				BackgroundTransparency=1,
				ZIndex=13
			})

			local checkBtn=mk("TextButton",btnsRow,{
				Size=hasGetKey and UDim2.new(.5,-4,1,0) or UDim2.fromScale(1,1),
				BackgroundColor3=rgb(18,18,22),
				BackgroundTransparency=.3,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(checkBtn,11)
			local cStroke=strokeOf(checkBtn,rgb(52,52,62),1,.35)
			attachButtonSheen(checkBtn,11)
			checkBtn.MouseEnter:Connect(function() tw(cStroke,.15,{Color=rgb(100,100,118),Transparency=.15},Enum.EasingStyle.Quad) end)
			checkBtn.MouseLeave:Connect(function() tw(cStroke,.15,{Color=rgb(52,52,62),Transparency=.35},Enum.EasingStyle.Quad) end)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
			bindText(checkLbl,{"Check Key","Проверить ключ"})

			if hasGetKey then
				local getBtn=mk("TextButton",btnsRow,{
					Position=UDim2.new(.5,4,0,0),
					Size=UDim2.new(.5,-4,1,0),
					BackgroundColor3=rgb(18,18,22),
					BackgroundTransparency=.3,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=13
				})
				round(getBtn,11)
				local gStroke=strokeOf(getBtn,rgb(52,52,62),1,.35)
				attachButtonSheen(getBtn,11)
				getBtn.MouseEnter:Connect(function() tw(gStroke,.15,{Color=rgb(100,100,118),Transparency=.15},Enum.EasingStyle.Quad) end)
				getBtn.MouseLeave:Connect(function() tw(gStroke,.15,{Color=rgb(52,52,62),Transparency=.35},Enum.EasingStyle.Quad) end)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
				bindText(getLbl,{"Get Key","Получить ключ"})

				local gSeq=0
				getBtn.Activated:Connect(function()
					if ctx.copyClip(wOpts.KeyUrl) then
						gSeq+=1
						local seq=gSeq
						getLbl.Text=tr({"Copied","Скопировано"})
						tw(gStroke,.14,{Color=C.ON,Transparency=.15},Enum.EasingStyle.Quad)
						task.delay(1.3,function()
							if seq==gSeq and getBtn.Parent then
								getLbl.Text=tr({"Get Key","Получить ключ"})
								tw(gStroke,.18,{Color=rgb(52,52,62),Transparency=.35},Enum.EasingStyle.Quad)
							end
						end)
					end
				end)
			end

			local function validateKey(input)
				local k=(input or ""):gsub("^%s+",""):gsub("%s+$","")
				if k=="" then return false end
				if type(wOpts.CheckKey)=="function" then
					local ok,res=pcall(wOpts.CheckKey,k)
					return ok and res==true
				end
				if type(wOpts.Keys)=="table" then
					for _,v in ipairs(wOpts.Keys) do
						if tostring(v)==k then return true end
					end
					return false
				end
				if wOpts.Key~=nil then
					return tostring(wOpts.Key)==k
				end
				return true
			end

			local errSeq=0
			local function trySubmit()
				local raw=keyBox.Text:gsub("^%s+",""):gsub("%s+$","")
				if validateKey(raw) then
					keyState="ok"
					if wOpts.SaveKey~=false and ctx.hasFS and raw~="" then
						ctx.ensureFolder(K.CFG_DIR)
						pcall(writefile,keyFile,raw)
					end
					tw(inputWrap,.18,{BackgroundColor3=rgb(20,58,30),BackgroundTransparency=.15},Enum.EasingStyle.Quad)
					tw(inputStroke,.18,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
					task.delay(.28,finishWelcome)
				else
					keyState="err"
					errSeq+=1
					local seq=errSeq
					tw(inputWrap,.14,{BackgroundColor3=rgb(64,18,22),BackgroundTransparency=.15},Enum.EasingStyle.Quad)
					tw(inputStroke,.14,{Color=rgb(235,72,72),Transparency=0},Enum.EasingStyle.Quad)
					task.delay(.85,function()
						if seq==errSeq and keyState=="err" and inputWrap.Parent then
							keyState="idle"
							tw(inputWrap,.22,{BackgroundColor3=idleBg,BackgroundTransparency=.32},Enum.EasingStyle.Quad)
							tw(inputStroke,.22,{Color=idleStroke,Transparency=.35},Enum.EasingStyle.Quad)
						end
					end)
				end
			end

			checkBtn.Activated:Connect(trySubmit)
			keyBox.FocusLost:Connect(function(enter)
				if enter then trySubmit() end
			end)
		end

		-- 3. Floating Social Pills (fixed width so "Copied" never resizes)
		local socialsList=wOpts.Socials or ctx.opts.Socials or {
			{
				key="telegram",
				url="https://t.me/onion347",
				handle="t.me/onion347",
				title="Telegram",
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/telegram.png",
				icon=K.SEND,
				tint=rgb(58,168,236),
				bg=rgb(16,32,44)
			},
			{
				key="youtube",
				url="https://youtube.com/@holdokxd",
				handle="@holdokxd",
				title="YouTube",
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/youtube.png",
				icon=K.YT,
				tint=rgb(232,82,82),
				bg=rgb(44,18,22)
			}
		}

		if #socialsList>0 then
			local socRow=mk("Frame",centerStack,{
				LayoutOrder=3,
				Size=UDim2.new(1,0,0,34),
				BackgroundTransparency=1,
				ZIndex=12
			})
			mk("UIListLayout",socRow,{
				FillDirection=Enum.FillDirection.Horizontal,
				HorizontalAlignment=Enum.HorizontalAlignment.Center,
				VerticalAlignment=Enum.VerticalAlignment.Center,
				Padding=UDim.new(0,8),
				SortOrder=Enum.SortOrder.LayoutOrder
			})

			for idx,s in ipairs(socialsList) do
				local shortName=getSocialName(s)
				local pill=mk("TextButton",socRow,{
					LayoutOrder=idx,
					Size=UDim2.fromOffset(124,32),
					BackgroundColor3=rgb(16,16,20),
					BackgroundTransparency=.35,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=13
				})
				round(pill,16)
				local pStroke=strokeOf(pill,rgb(48,48,58),1,.4)
				attachButtonSheen(pill,16)

				local inner=mk("Frame",pill,{
					Size=UDim2.fromScale(1,1),
					BackgroundTransparency=1,
					ZIndex=14
				})
				mk("UIListLayout",inner,{
					FillDirection=Enum.FillDirection.Horizontal,
					HorizontalAlignment=Enum.HorizontalAlignment.Center,
					VerticalAlignment=Enum.VerticalAlignment.Center,
					Padding=UDim.new(0,7),
					SortOrder=Enum.SortOrder.LayoutOrder
				})

				local iconBox=mk("Frame",inner,{
					LayoutOrder=1,
					Size=UDim2.fromOffset(18,18),
					BackgroundColor3=s.bg or C.BG,
					BorderSizePixel=0,
					ClipsDescendants=true,
					ZIndex=15
				})
				round(iconBox,9)

				local iconImg=mk("ImageLabel",iconBox,{
					AnchorPoint=vec2(.5,.5),
					Position=UDim2.fromScale(.5,.5),
					Size=UDim2.fromOffset(11,11),
					BackgroundTransparency=1,
					Image=s.icon or "",
					ImageColor3=s.tint or C.TXT,
					ScaleType=Enum.ScaleType.Fit,
					ZIndex=16
				})

				if s.image then
					ctx.loadCustomImg(iconImg,s.image,"wsocial_"..(s.key or idx),function()
						iconImg.Size=UDim2.fromScale(1,1)
						iconImg.ScaleType=Enum.ScaleType.Crop
						iconImg.ImageColor3=Color3.new(1,1,1)
						round(iconImg,9)
						iconBox.BackgroundTransparency=1
					end)
				end

				local pillLbl=mk("TextLabel",inner,{
					LayoutOrder=2,
					BackgroundTransparency=1,
					Size=UDim2.fromOffset(0,32),
					AutomaticSize=Enum.AutomaticSize.X,
					Text=shortName,
					TextColor3=rgb(218,218,226),
					TextSize=11,
					Font=Enum.Font.GothamMedium,
					ZIndex=15
				})

				pill.MouseEnter:Connect(function()
					tw(pStroke,.15,{Color=s.tint or rgb(90,90,105),Transparency=.2},Enum.EasingStyle.Quad)
				end)
				pill.MouseLeave:Connect(function()
					tw(pStroke,.15,{Color=rgb(48,48,58),Transparency=.4},Enum.EasingStyle.Quad)
				end)

				local cSeq=0
				pill.Activated:Connect(function()
					if ctx.copyClip(s.url or "") then
						cSeq+=1
						local seq=cSeq
						pillLbl.Text=tr({"Copied","Скопировано"})
						tw(pStroke,.14,{Color=C.ON,Transparency=.15},Enum.EasingStyle.Quad)
						task.delay(1.2,function()
							if seq==cSeq and pill.Parent then
								pillLbl.Text=shortName
								tw(pStroke,.18,{Color=rgb(48,48,58),Transparency=.4},Enum.EasingStyle.Quad)
							end
						end)
					end
				end)
			end
		end

		-- 4. Minimal Floating Changelog
		local logsList=wOpts.Changelog or ctx.opts.Changelog or {}
		if #logsList>0 then
			local logsWrap=mk("Frame",centerStack,{
				LayoutOrder=4,
				Size=UDim2.new(1,0,0,math.min(106,30+#logsList*42)),
				BackgroundColor3=rgb(14,14,18),
				BackgroundTransparency=.45,
				BorderSizePixel=0,
				ClipsDescendants=true,
				ZIndex=12
			})
			round(logsWrap,13)
			strokeOf(logsWrap,rgb(42,42,50),1,.45)

			local logsTitle=lbl(logsWrap,tr({"Changelog","Логи"}),UDim2.new(1,-20,0,22),UDim2.fromOffset(12,4),C.SUB,10,Enum.Font.GothamSemibold,nil,13)
			bindText(logsTitle,{"Changelog","Логи"})

			mk("Frame",logsWrap,{
				Size=UDim2.new(1,-24,0,1),
				Position=UDim2.fromOffset(12,26),
				BackgroundColor3=rgb(38,38,46),
				BackgroundTransparency=.4,
				BorderSizePixel=0,
				ZIndex=13
			})

			local logsScroll=mk("ScrollingFrame",logsWrap,{
				Position=UDim2.fromOffset(0,27),
				Size=UDim2.new(1,0,1,-27),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				ScrollBarThickness=0,
				AutomaticCanvasSize=Enum.AutomaticSize.Y,
				CanvasSize=UDim2.new(),
				ScrollingDirection=Enum.ScrollingDirection.Y,
				ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
				ZIndex=13
			})
			mk("UIPadding",logsScroll,{PaddingTop=UDim.new(0,6),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
			mk("UIListLayout",logsScroll,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
			addScrollFade(logsScroll,rgb(10,10,12),16,10)

			for idx,entry in ipairs(logsList) do
				local row=mk("Frame",logsScroll,{
					LayoutOrder=idx,
					Size=UDim2.new(1,0,0,0),
					AutomaticSize=Enum.AutomaticSize.Y,
					BackgroundTransparency=1,
					ZIndex=14
				})
				mk("UIListLayout",row,{Padding=UDim.new(0,1),SortOrder=Enum.SortOrder.LayoutOrder})
				mk("TextLabel",row,{
					LayoutOrder=1,
					BackgroundTransparency=1,
					Size=UDim2.new(1,0,0,14),
					Text=tostring(entry.ver or ""),
					TextColor3=idx==1 and C.ON or C.TXT,
					TextSize=11,
					Font=Enum.Font.GothamSemibold,
					TextXAlignment=Enum.TextXAlignment.Left,
					ZIndex=15
				})
				local dL=mk("TextLabel",row,{
					LayoutOrder=2,
					BackgroundTransparency=1,
					Size=UDim2.new(1,0,0,0),
					AutomaticSize=Enum.AutomaticSize.Y,
					Text=tr(entry.text),
					TextColor3=rgb(155,155,165),
					TextSize=10,
					Font=Enum.Font.Gotham,
					TextWrapped=true,
					TextXAlignment=Enum.TextXAlignment.Left,
					ZIndex=15
				})
				bindText(dL,entry.text)
			end
		end
	end
end
