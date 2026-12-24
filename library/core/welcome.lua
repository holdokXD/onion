return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,hoverBg,addScrollFade,attachButtonSheen,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.hoverBg,ctx.addScrollFade,ctx.attachButtonSheen,ctx.fadeOutTree
	local K,C=ctx.K,ctx.C
	local tr,bindText=ctx.tr,ctx.bindText
	local vec2,rgb=Vector2.new,Color3.fromRGB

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

	function ctx.showWelcome(wOpts,onDone)
		wOpts=type(wOpts)=="table" and wOpts or {}

		local welcomeGui=mk("ScreenGui",ctx.onion,{
			Name="OnionWelcome",
			IgnoreGuiInset=true,
			ResetOnSpawn=false,
			DisplayOrder=100,
			ZIndexBehavior=Enum.ZIndexBehavior.Sibling
		})

		local backdrop=mk("Frame",welcomeGui,{
			Size=UDim2.fromScale(1,1),
			BackgroundColor3=Color3.new(0,0,0),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Active=false,
			ZIndex=1
		})
		tw(backdrop,.22,{BackgroundTransparency=.42},Enum.EasingStyle.Quad)

		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or vec2(960,540)
		local winW=math.min(500,math.max(420,vp.X-20))
		local winH=math.min(300,math.max(260,vp.Y-40))
		local winX=math.floor((vp.X-winW)*.5)
		local winY=math.floor((vp.Y-winH)*.5)

		local frame=mk("Frame",welcomeGui,{
			Name="WelcomeMain",
			Size=UDim2.fromOffset(winW,winH),
			Position=UDim2.fromOffset(winX,winY),
			BackgroundColor3=Color3.new(0,0,0),
			BorderSizePixel=0,
			Active=true,
			ZIndex=3
		})
		round(frame,25)
		addSoftGlow(frame,25,true)

		-- Dragging (same behavior as main window)
		frame.InputBegan:Connect(function(i)
			if ctx.isDragging and ctx.isDragging() then return end
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			if not ctx.startDrag then return end
			local startMouse=i.Position
			local startX,startY=winX,winY
			ctx.startDrag(i,function(pos)
				local d=pos-startMouse
				winX=math.floor(startX+d.X+.5)
				winY=math.floor(startY+d.Y+.5)
				frame.Position=UDim2.fromOffset(winX,winY)
			end)
		end)

		local closeBtn=mk("TextButton",frame,{
			Size=UDim2.fromOffset(28,28),
			Position=UDim2.new(1,-36,0,5),
			BackgroundTransparency=1,
			Text="×",
			TextColor3=C.SUB,
			TextSize=28,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=10
		})
		closeBtn.MouseEnter:Connect(function() tw(closeBtn,.16,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		closeBtn.MouseLeave:Connect(function() tw(closeBtn,.16,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

		local doneFlag=false
		local pickedLang=nil

		local function finishWelcome()
			if doneFlag then return end
			doneFlag=true
			fadeOutTree(frame,.2)
			tw(frame,.2,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			tw(backdrop,.2,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(.22,function()
				if welcomeGui.Parent then welcomeGui:Destroy() end
				if onDone then onDone(pickedLang) end
			end)
		end

		closeBtn.Activated:Connect(function()
			if doneFlag then return end
			doneFlag=true
			if welcomeGui.Parent then welcomeGui:Destroy() end
			if ctx.unloadMenu then ctx.unloadMenu() end
		end)

		-- Vertical divider between left (logs + socials) and right (key system + language)
		local split=0.54
		mk("Frame",frame,{
			Size=UDim2.new(0,1,1,-28),
			Position=UDim2.new(split,0,0,14),
			BackgroundColor3=rgb(30,30,34),
			BorderSizePixel=0,
			ZIndex=4
		})

		-- ==================== LEFT COLUMN: LOGS + SOCIALS ====================
		local leftCol=mk("Frame",frame,{
			Position=UDim2.fromOffset(14,14),
			Size=UDim2.new(split,-24,1,-28),
			BackgroundTransparency=1,
			ZIndex=5
		})

		-- Logs card (matches Info tab)
		local logsCard=mk("Frame",leftCol,{
			Size=UDim2.new(1,0,0,130),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			ClipsDescendants=true,
			ZIndex=5
		})
		round(logsCard,16)
		strokeOf(logsCard,rgb(30,30,35))

		local logsTitle=lbl(logsCard,tr({"Changelog","Логи"}),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,7)
		bindText(logsTitle,{"Changelog","Логи"})

		mk("Frame",logsCard,{
			Size=UDim2.new(1,-20,0,1),
			Position=UDim2.fromOffset(10,27),
			BackgroundColor3=rgb(26,26,30),
			BorderSizePixel=0,
			ZIndex=6
		})

		local logsScroll=mk("ScrollingFrame",logsCard,{
			Position=UDim2.fromOffset(0,28),
			Size=UDim2.new(1,0,1,-28),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			ScrollBarThickness=0,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,
			CanvasSize=UDim2.new(),
			ScrollingDirection=Enum.ScrollingDirection.Y,
			ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
			ZIndex=6
		})
		mk("UIPadding",logsScroll,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
		mk("UIListLayout",logsScroll,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(logsScroll,rgb(11,11,13),12,12)

		local logsList=wOpts.Changelog or ctx.opts.Changelog or {}
		if #logsList==0 then
			local emptyL=lbl(logsScroll,tr({"No changelog yet","Логов пока нет"}),UDim2.new(1,0,0,18),UDim2.new(),C.DIM,10,Enum.Font.GothamMedium,Enum.TextXAlignment.Center,8)
			bindText(emptyL,{"No changelog yet","Логов пока нет"})
		else
			for idx,entry in ipairs(logsList) do
				local item=mk("Frame",logsScroll,{
					LayoutOrder=idx,
					Size=UDim2.new(1,0,0,0),
					AutomaticSize=Enum.AutomaticSize.Y,
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					ZIndex=7
				})
				round(item,10)
				strokeOf(item)
				mk("UIPadding",item,{PaddingTop=UDim.new(0,7),PaddingBottom=UDim.new(0,7),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
				mk("UIListLayout",item,{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder})
				mk("TextLabel",item,{
					LayoutOrder=1,
					BackgroundTransparency=1,
					Size=UDim2.new(1,0,0,13),
					Text=tostring(entry.ver or ""),
					TextColor3=idx==1 and C.ON or C.TXT,
					TextSize=11,
					Font=Enum.Font.GothamSemibold,
					TextXAlignment=Enum.TextXAlignment.Left,
					ZIndex=8
				})
				local dL=mk("TextLabel",item,{
					LayoutOrder=2,
					BackgroundTransparency=1,
					Size=UDim2.new(1,0,0,0),
					AutomaticSize=Enum.AutomaticSize.Y,
					Text=tr(entry.text),
					TextColor3=C.SUB,
					TextSize=10,
					Font=Enum.Font.GothamMedium,
					TextWrapped=true,
					TextXAlignment=Enum.TextXAlignment.Left,
					ZIndex=8
				})
				bindText(dL,entry.text)
			end
		end

		-- Socials list (matches Info tab style)
		local socialsScroll=mk("ScrollingFrame",leftCol,{
			Position=UDim2.fromOffset(0,138),
			Size=UDim2.new(1,0,1,-138),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			ScrollBarThickness=0,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,
			CanvasSize=UDim2.new(),
			ScrollingDirection=Enum.ScrollingDirection.Y,
			ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
			ZIndex=5
		})
		mk("UIPadding",socialsScroll,{PaddingTop=UDim.new(0,1),PaddingBottom=UDim.new(0,2),PaddingLeft=UDim.new(0,1),PaddingRight=UDim.new(0,1)})
		mk("UIListLayout",socialsScroll,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(socialsScroll,Color3.new(0,0,0),12,10)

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

		for idx,s in ipairs(socialsList) do
			local shortName=getSocialName(s)
			local scard=mk("Frame",socialsScroll,{
				LayoutOrder=idx,
				Size=UDim2.new(1,0,0,60),
				BackgroundColor3=rgb(15,15,18),
				BorderSizePixel=0,
				ZIndex=6
			})
			round(scard,12)
			strokeOf(scard,rgb(32,32,38))

			local iconBox=mk("Frame",scard,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.new(0,9,.5,0),
				Size=UDim2.fromOffset(30,30),
				BackgroundColor3=s.bg or C.BG,
				BorderSizePixel=0,
				ClipsDescendants=true,
				ZIndex=7
			})
			round(iconBox,8)
			local iconStroke=strokeOf(iconBox,s.tint or C.SUB,1,.7)

			local iconImg=mk("ImageLabel",iconBox,{
				AnchorPoint=vec2(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.fromOffset(15,15),
				BackgroundTransparency=1,
				Image=s.icon or "",
				ImageColor3=s.tint or C.TXT,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=8
			})

			if s.image then
				ctx.loadCustomImg(iconImg,s.image,"wsocial_"..(s.key or idx),function()
					iconImg.Size=UDim2.fromScale(1,1)
					iconImg.ScaleType=Enum.ScaleType.Crop
					iconImg.ImageColor3=Color3.new(1,1,1)
					round(iconImg,8)
					iconBox.BackgroundTransparency=1
					iconStroke.Transparency=1
				end)
			end

			lbl(scard,shortName,UDim2.new(1,-124,0,15),UDim2.fromOffset(47,13),C.TXT,11,Enum.Font.GothamSemibold,nil,7)
			lbl(scard,s.handle or s.url or "",UDim2.new(1,-124,0,13),UDim2.fromOffset(47,30),C.LINK,9,Enum.Font.GothamMedium,nil,7)

			local joinBtn=mk("TextButton",scard,{
				AnchorPoint=vec2(1,.5),
				Position=UDim2.new(1,-9,.5,0),
				Size=UDim2.fromOffset(66,24),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=7
			})
			round(joinBtn,7)
			local jStroke=strokeOf(joinBtn)
			hoverBg(joinBtn,C.BG,C.HOV)
			attachButtonSheen(joinBtn,7)

			local joinLbl=lbl(joinBtn,tr({"Join","Перейти"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,10,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,9)
			bindText(joinLbl,{"Join","Перейти"})

			local cSeq=0
			joinBtn.Activated:Connect(function()
				if ctx.copyClip(s.url or "") then
					cSeq+=1
					local seq=cSeq
					joinLbl.Text=tr({"Copied","Скопировано"})
					tw(jStroke,.14,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
					task.delay(1.2,function()
						if seq==cSeq and joinBtn.Parent then
							joinLbl.Text=tr({"Join","Перейти"})
							tw(jStroke,.18,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
						end
					end)
				end
			end)
		end

		-- ==================== RIGHT COLUMN: KEY SYSTEM + LANGUAGE ====================
		local rightCol=mk("Frame",frame,{
			Position=UDim2.new(split,10,0,14),
			Size=UDim2.new(1-split,-24,1,-28),
			BackgroundTransparency=1,
			ZIndex=5
		})

		-- Header (title + version)
		local titleRow=mk("Frame",rightCol,{
			Position=UDim2.fromOffset(2,0),
			Size=UDim2.new(1,-28,0,26),
			BackgroundTransparency=1,
			ZIndex=6
		})
		mk("UIListLayout",titleRow,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,7),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		mk("TextLabel",titleRow,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,22),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=wOpts.Title or K.TITLE,
			TextColor3=rgb(238,238,242),
			TextSize=13,
			Font=Enum.Font.GothamBold,
			ZIndex=7
		})

		local verPill=mk("Frame",titleRow,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(0,17),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=7
		})
		round(verPill,6)
		strokeOf(verPill,C.STROKE,1,.15)
		mk("UIPadding",verPill,{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,6)})
		mk("TextLabel",verPill,{
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,17),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=K.VER,
			TextColor3=C.ON,
			TextSize=9,
			Font=Enum.Font.GothamSemibold,
			ZIndex=8
		})

		mk("Frame",rightCol,{
			Position=UDim2.fromOffset(0,32),
			Size=UDim2.new(1,0,0,1),
			BackgroundColor3=rgb(26,26,30),
			BorderSizePixel=0,
			ZIndex=6
		})

		-- Key System card (middle)
		local keyOn=wOpts.KeySystem==true
		local authCard=mk("Frame",rightCol,{
			Position=UDim2.fromOffset(0,42),
			Size=UDim2.new(1,0,1,-92),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			ZIndex=6
		})
		round(authCard,16)
		strokeOf(authCard,rgb(30,30,35))

		local authTitle=lbl(authCard,tr(keyOn and {"Key System","Ключ-система"} or {"Launch","Запуск"}),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,7)
		bindText(authTitle,keyOn and {"Key System","Ключ-система"} or {"Launch","Запуск"})

		mk("Frame",authCard,{
			Size=UDim2.new(1,-20,0,1),
			Position=UDim2.fromOffset(10,27),
			BackgroundColor3=rgb(26,26,30),
			BorderSizePixel=0,
			ZIndex=7
		})

		local authBody=mk("Frame",authCard,{
			Position=UDim2.fromOffset(8,36),
			Size=UDim2.new(1,-16,1,-44),
			BackgroundTransparency=1,
			ZIndex=7
		})

		if not keyOn then
			local launchBtn=mk("TextButton",authBody,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.fromScale(0,.5),
				Size=UDim2.new(1,0,0,36),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=8
			})
			round(launchBtn,10)
			strokeOf(launchBtn)
			hoverBg(launchBtn,C.BG,C.HOV)
			attachButtonSheen(launchBtn,10)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,12,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,10)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local keyWrap=mk("Frame",authBody,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.fromScale(0,.5),
				Size=UDim2.new(1,0,0,78),
				BackgroundTransparency=1,
				ZIndex=7
			})

			local inputWrap=mk("Frame",keyWrap,{
				Size=UDim2.new(1,0,0,36),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=8
			})
			round(inputWrap,10)
			local inputStroke=strokeOf(inputWrap)

			local keyFile=K.CFG_DIR.."/_key.txt"
			local savedKey=""
			if wOpts.SaveKey~=false and ctx.hasFS and isfile(keyFile) then
				local ok,data=pcall(readfile,keyFile)
				if ok and type(data)=="string" then
					savedKey=data:gsub("^%s+",""):gsub("%s+$","")
				end
			end

			local keyBox=mk("TextBox",inputWrap,{
				Position=UDim2.fromOffset(10,0),
				Size=UDim2.new(1,-20,1,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text=savedKey,
				PlaceholderText=tr({"Enter key...","Введите ключ..."}),
				PlaceholderColor3=C.DIM,
				TextColor3=C.TXT,
				TextSize=11,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Center,
				ClearTextOnFocus=false,
				ZIndex=9
			})
			bindText(keyBox,{"Enter key...","Введите ключ..."},"PlaceholderText")

			local keyState="idle"
			keyBox.Focused:Connect(function()
				if keyState=="idle" then
					tw(inputStroke,.16,{Color=rgb(72,72,82),Transparency=0},Enum.EasingStyle.Quad)
				end
			end)
			keyBox.FocusLost:Connect(function()
				if keyState=="idle" then
					tw(inputStroke,.16,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
				end
			end)

			local hasGetKey=type(wOpts.KeyUrl)=="string" and wOpts.KeyUrl~=""
			local btnsRow=mk("Frame",keyWrap,{
				Position=UDim2.fromOffset(0,44),
				Size=UDim2.new(1,0,0,34),
				BackgroundTransparency=1,
				ZIndex=8
			})

			local checkBtn=mk("TextButton",btnsRow,{
				Size=hasGetKey and UDim2.new(.5,-3,1,0) or UDim2.fromScale(1,1),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=8
			})
			round(checkBtn,10)
			strokeOf(checkBtn)
			hoverBg(checkBtn,C.BG,C.HOV)
			attachButtonSheen(checkBtn,10)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,10)
			bindText(checkLbl,{"Check Key","Проверить"})

			if hasGetKey then
				local getBtn=mk("TextButton",btnsRow,{
					Position=UDim2.new(.5,3,0,0),
					Size=UDim2.new(.5,-3,1,0),
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=8
				})
				round(getBtn,10)
				local gStroke=strokeOf(getBtn)
				hoverBg(getBtn,C.BG,C.HOV)
				attachButtonSheen(getBtn,10)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,10)
				bindText(getLbl,{"Get Key","Получить"})

				local gSeq=0
				getBtn.Activated:Connect(function()
					if ctx.copyClip(wOpts.KeyUrl) then
						gSeq+=1
						local seq=gSeq
						getLbl.Text=tr({"Copied","Скопировано"})
						tw(gStroke,.14,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
						task.delay(1.3,function()
							if seq==gSeq and getBtn.Parent then
								getLbl.Text=tr({"Get Key","Получить"})
								tw(gStroke,.18,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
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
					tw(inputWrap,.18,{BackgroundColor3=rgb(20,54,28)},Enum.EasingStyle.Quad)
					tw(inputStroke,.18,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
					task.delay(.28,finishWelcome)
				else
					keyState="err"
					errSeq+=1
					local seq=errSeq
					tw(inputWrap,.14,{BackgroundColor3=rgb(58,18,22)},Enum.EasingStyle.Quad)
					tw(inputStroke,.14,{Color=rgb(235,72,72),Transparency=0},Enum.EasingStyle.Quad)
					task.delay(.85,function()
						if seq==errSeq and keyState=="err" and inputWrap.Parent then
							keyState="idle"
							tw(inputWrap,.22,{BackgroundColor3=C.BG},Enum.EasingStyle.Quad)
							tw(inputStroke,.22,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
						end
					end)
				end
			end

			checkBtn.Activated:Connect(trySubmit)
			keyBox.FocusLost:Connect(function(enter)
				if enter then trySubmit() end
			end)
		end

		-- Language Switcher (bottom of right column)
		local langWrap=mk("Frame",rightCol,{
			AnchorPoint=vec2(0,1),
			Position=UDim2.fromScale(0,1),
			Size=UDim2.new(1,0,0,40),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			ZIndex=6
		})
		round(langWrap,12)
		strokeOf(langWrap,rgb(30,30,35))

		local langInd=mk("Frame",langWrap,{
			Position=ctx.lang=="Русский" and UDim2.new(.5,2,0,4) or UDim2.new(0,4,0,4),
			Size=UDim2.new(.5,-6,1,-8),
			BackgroundColor3=C.HOV,
			BorderSizePixel=0,
			ZIndex=7
		})
		round(langInd,8)

		local enBtn=mk("TextButton",langWrap,{
			Size=UDim2.new(.5,0,1,0),
			Position=UDim2.fromScale(0,0),
			BackgroundTransparency=1,
			Text="English",
			TextColor3=ctx.lang=="Русский" and C.SUB or C.TXT,
			TextSize=11,
			Font=Enum.Font.GothamSemibold,
			AutoButtonColor=false,
			ZIndex=8
		})

		local ruBtn=mk("TextButton",langWrap,{
			Size=UDim2.new(.5,0,1,0),
			Position=UDim2.fromScale(.5,0),
			BackgroundTransparency=1,
			Text="Русский",
			TextColor3=ctx.lang=="Русский" and C.TXT or C.SUB,
			TextSize=11,
			Font=Enum.Font.GothamSemibold,
			AutoButtonColor=false,
			ZIndex=8
		})

		local function pickLang(langName)
			pickedLang=langName
			ctx.lang=langName
			local isRu=langName=="Русский"
			tw(langInd,.22,{Position=isRu and UDim2.new(.5,2,0,4) or UDim2.new(0,4,0,4)})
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
	end
end
