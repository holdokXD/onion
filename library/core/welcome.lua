return function(ctx)
	local mk,tw,round,strokeOf,lbl,hoverBg,addScrollFade,attachButtonSheen,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.lbl,ctx.hoverBg,ctx.addScrollFade,ctx.attachButtonSheen,ctx.fadeOutTree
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

		local uiLayer=mk("Frame",backdrop,{
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			ZIndex=10
		})

		-- Top-right controls (EN/RU + Close)
		local topControls=mk("Frame",uiLayer,{
			AnchorPoint=vec2(1,0),
			Position=UDim2.new(1,-18,0,16),
			Size=UDim2.fromOffset(110,28),
			BackgroundTransparency=1,
			ZIndex=12
		})

		local langWrap=mk("Frame",topControls,{
			AnchorPoint=vec2(0,.5),
			Position=UDim2.new(0,0,.5,0),
			Size=UDim2.fromOffset(74,26),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			ZIndex=13
		})
		round(langWrap,10)
		strokeOf(langWrap,rgb(30,30,35))

		local langInd=mk("Frame",langWrap,{
			Position=ctx.lang=="Русский" and UDim2.fromOffset(38,3) or UDim2.fromOffset(3,3),
			Size=UDim2.fromOffset(33,20),
			BackgroundColor3=C.HOV,
			BorderSizePixel=0,
			ZIndex=14
		})
		round(langInd,7)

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
			BackgroundColor3=rgb(11,11,13),
			Text="×",
			TextColor3=C.SUB,
			TextSize=20,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=13
		})
		round(closeBtn,10)
		strokeOf(closeBtn,rgb(30,30,35))
		hoverBg(closeBtn,rgb(11,11,13),C.HOV)
		closeBtn.MouseEnter:Connect(function() tw(closeBtn,.15,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		closeBtn.MouseLeave:Connect(function() tw(closeBtn,.15,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

		-- Center stack (main menu style)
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
			Padding=UDim.new(0,12),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		-- 1. Title + Version
		local heroWrap=mk("Frame",centerStack,{
			LayoutOrder=1,
			Size=UDim2.new(1,0,0,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",heroWrap,{
			HorizontalAlignment=Enum.HorizontalAlignment.Center,
			Padding=UDim.new(0,8),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		local titleRow=mk("Frame",heroWrap,{
			LayoutOrder=1,
			Size=UDim2.fromOffset(0,28),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",titleRow,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,8),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		mk("TextLabel",titleRow,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,28),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=wOpts.Title or K.TITLE,
			TextColor3=rgb(238,238,242),
			TextSize=22,
			Font=Enum.Font.GothamBold,
			ZIndex=13
		})

		local verPill=mk("Frame",titleRow,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(0,19),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=13
		})
		round(verPill,6)
		strokeOf(verPill,C.STROKE,1,.15)
		mk("UIPadding",verPill,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7)})
		mk("TextLabel",verPill,{
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,19),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=K.VER,
			TextColor3=C.ON,
			TextSize=10,
			Font=Enum.Font.GothamSemibold,
			ZIndex=14
		})

		mk("Frame",heroWrap,{
			LayoutOrder=2,
			Size=UDim2.new(1,0,0,1),
			BackgroundColor3=rgb(26,26,30),
			BorderSizePixel=0,
			ZIndex=12
		})

		local doneFlag=false
		local function finishWelcome()
			if doneFlag then return end
			doneFlag=true
			fadeOutTree(uiLayer,.22)
			tw(backdrop,.26,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(.26,function()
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

		-- 2. Key System OR Launch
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
				Size=UDim2.new(1,0,0,36),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(launchBtn,10)
			strokeOf(launchBtn)
			hoverBg(launchBtn,C.BG,C.HOV)
			attachButtonSheen(launchBtn,10)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,12,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local inputWrap=mk("Frame",authWrap,{
				LayoutOrder=1,
				Size=UDim2.new(1,0,0,36),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=13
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
				Position=UDim2.fromOffset(12,0),
				Size=UDim2.new(1,-24,1,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text=savedKey,
				PlaceholderText=tr({"Enter key...","Введите ключ..."}),
				PlaceholderColor3=C.DIM,
				TextColor3=C.TXT,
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
					tw(inputStroke,.16,{Color=rgb(72,72,82),Transparency=0},Enum.EasingStyle.Quad)
				end
			end)
			keyBox.FocusLost:Connect(function()
				if keyState=="idle" then
					tw(inputStroke,.16,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
				end
			end)

			local hasGetKey=type(wOpts.KeyUrl)=="string" and wOpts.KeyUrl~=""
			local btnsRow=mk("Frame",authWrap,{
				LayoutOrder=2,
				Size=UDim2.new(1,0,0,34),
				BackgroundTransparency=1,
				ZIndex=13
			})

			local checkBtn=mk("TextButton",btnsRow,{
				Size=hasGetKey and UDim2.new(.5,-4,1,0) or UDim2.fromScale(1,1),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(checkBtn,10)
			strokeOf(checkBtn)
			hoverBg(checkBtn,C.BG,C.HOV)
			attachButtonSheen(checkBtn,10)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
			bindText(checkLbl,{"Check Key","Проверить ключ"})

			if hasGetKey then
				local getBtn=mk("TextButton",btnsRow,{
					Position=UDim2.new(.5,4,0,0),
					Size=UDim2.new(.5,-4,1,0),
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=13
				})
				round(getBtn,10)
				local gStroke=strokeOf(getBtn)
				hoverBg(getBtn,C.BG,C.HOV)
				attachButtonSheen(getBtn,10)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
				bindText(getLbl,{"Get Key","Получить ключ"})

				local gSeq=0
				getBtn.Activated:Connect(function()
					if ctx.copyClip(wOpts.KeyUrl) then
						gSeq+=1
						local seq=gSeq
						getLbl.Text=tr({"Copied","Скопировано"})
						tw(gStroke,.14,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
						task.delay(1.3,function()
							if seq==gSeq and getBtn.Parent then
								getLbl.Text=tr({"Get Key","Получить ключ"})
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

		-- 3. Socials (fixed size so "Copied" never shifts layout)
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
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=13
				})
				round(pill,10)
				local pStroke=strokeOf(pill)
				hoverBg(pill,C.BG,C.HOV)
				attachButtonSheen(pill,10)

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
				round(iconBox,6)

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
						round(iconImg,6)
						iconBox.BackgroundTransparency=1
					end)
				end

				local pillLbl=mk("TextLabel",inner,{
					LayoutOrder=2,
					BackgroundTransparency=1,
					Size=UDim2.fromOffset(0,32),
					AutomaticSize=Enum.AutomaticSize.X,
					Text=shortName,
					TextColor3=C.TXT,
					TextSize=11,
					Font=Enum.Font.GothamMedium,
					ZIndex=15
				})

				local cSeq=0
				pill.Activated:Connect(function()
					if ctx.copyClip(s.url or "") then
						cSeq+=1
						local seq=cSeq
						pillLbl.Text=tr({"Copied","Скопировано"})
						tw(pStroke,.14,{Color=C.ON,Transparency=0},Enum.EasingStyle.Quad)
						task.delay(1.2,function()
							if seq==cSeq and pill.Parent then
								pillLbl.Text=shortName
								tw(pStroke,.18,{Color=C.STROKE,Transparency=.1},Enum.EasingStyle.Quad)
							end
						end)
					end
				end)
			end
		end

		-- 4. Changelog (matches Info tab card style)
		local logsList=wOpts.Changelog or ctx.opts.Changelog or {}
		if #logsList>0 then
			local logsCard=mk("Frame",centerStack,{
				LayoutOrder=4,
				Size=UDim2.new(1,0,0,math.min(130,36+#logsList*48)),
				BackgroundColor3=rgb(11,11,13),
				BorderSizePixel=0,
				ClipsDescendants=true,
				ZIndex=12
			})
			round(logsCard,16)
			strokeOf(logsCard,rgb(30,30,35))

			local logsTitle=lbl(logsCard,tr({"Changelog","Логи"}),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,13)
			bindText(logsTitle,{"Changelog","Логи"})

			mk("Frame",logsCard,{
				Size=UDim2.new(1,-20,0,1),
				Position=UDim2.fromOffset(10,27),
				BackgroundColor3=rgb(26,26,30),
				BorderSizePixel=0,
				ZIndex=13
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
				ZIndex=13
			})
			mk("UIPadding",logsScroll,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
			mk("UIListLayout",logsScroll,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})
			addScrollFade(logsScroll,rgb(11,11,13),16,12)

			for idx,entry in ipairs(logsList) do
				local item=mk("Frame",logsScroll,{
					LayoutOrder=idx,
					Size=UDim2.new(1,0,0,0),
					AutomaticSize=Enum.AutomaticSize.Y,
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					ZIndex=14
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
					ZIndex=15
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
					ZIndex=15
				})
				bindText(dL,entry.text)
			end
		end
	end
end
