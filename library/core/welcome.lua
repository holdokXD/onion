return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,hoverBg,addScrollFade,attachButtonSheen,fadeOutTree=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.hoverBg,ctx.addScrollFade,ctx.attachButtonSheen,ctx.fadeOutTree
	local K,C=ctx.K,ctx.C
	local tr,bindText=ctx.tr,ctx.bindText
	local vec2,rgb=Vector2.new,Color3.fromRGB

	return function(wOpts)
		wOpts=type(wOpts)=="table" and wOpts or {}
		if ctx.holdWelcome then ctx.holdWelcome() end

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
		local winW,winH=500,300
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

		local doneFlag=false
		local function finishWelcome()
			if doneFlag then return end
			doneFlag=true
			fadeOutTree(frame,.2)
			tw(frame,.2,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			tw(backdrop,.2,{BackgroundTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(.22,function()
				if welcomeGui.Parent then welcomeGui:Destroy() end
				if type(wOpts.OnSuccess)=="function" then pcall(wOpts.OnSuccess) end
				if ctx.releaseWelcome then ctx.releaseWelcome() end
			end)
		end

		local hdr=mk("Frame",frame,{
			Size=UDim2.new(1,0,0,38),
			BackgroundTransparency=1,
			ZIndex=6
		})

		local titleRow=mk("Frame",hdr,{
			Position=UDim2.fromOffset(16,0),
			Size=UDim2.new(1,-130,1,0),
			BackgroundTransparency=1,
			ZIndex=7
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
			Size=UDim2.fromOffset(0,20),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=wOpts.Title or K.TITLE,
			TextColor3=rgb(238,238,242),
			TextSize=13,
			Font=Enum.Font.GothamBold,
			ZIndex=8
		})

		local verPill=mk("Frame",titleRow,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(0,17),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=8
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
			ZIndex=9
		})

		if ctx.makeLangToggle then
			ctx.makeLangToggle(hdr,42,8)
		end

		local closeBtn=mk("TextButton",hdr,{
			AnchorPoint=vec2(1,.5),
			Position=UDim2.new(1,-10,.5,0),
			Size=UDim2.fromOffset(26,26),
			BackgroundTransparency=1,
			Text="×",
			TextColor3=C.SUB,
			TextSize=24,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=8
		})
		closeBtn.MouseEnter:Connect(function() tw(closeBtn,.16,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		closeBtn.MouseLeave:Connect(function() tw(closeBtn,.16,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)
		closeBtn.Activated:Connect(function()
			if doneFlag then return end
			doneFlag=true
			if welcomeGui.Parent then welcomeGui:Destroy() end
			if ctx.unloadMenu then ctx.unloadMenu() end
		end)

		mk("Frame",frame,{
			Size=UDim2.new(1,-28,0,1),
			Position=UDim2.fromOffset(14,38),
			BackgroundColor3=rgb(30,30,34),
			BorderSizePixel=0,
			ZIndex=5
		})

		local contentWrap=mk("Frame",frame,{
			Position=UDim2.fromOffset(14,46),
			Size=UDim2.new(1,-28,1,-60),
			BackgroundTransparency=1,
			ZIndex=5
		})

		local leftCol=mk("Frame",contentWrap,{
			Position=UDim2.fromOffset(0,0),
			Size=UDim2.new(.5,-4,1,0),
			BackgroundTransparency=1,
			ZIndex=5
		})

		local keyOn=wOpts.KeySystem==true

		local authCard=mk("Frame",leftCol,{
			Position=UDim2.fromOffset(0,0),
			Size=UDim2.new(1,0,.5,-4),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			ClipsDescendants=true,
			ZIndex=5
		})
		round(authCard,16)
		strokeOf(authCard,rgb(30,30,35))

		local authTitleText=keyOn and {"Key System","Ключ-система"} or {"Launch","Запуск"}
		local authTitle=lbl(authCard,tr(authTitleText),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,7)
		bindText(authTitle,authTitleText)

		mk("Frame",authCard,{
			Size=UDim2.new(1,-20,0,1),
			Position=UDim2.fromOffset(10,27),
			BackgroundColor3=rgb(26,26,30),
			BorderSizePixel=0,
			ZIndex=6
		})

		local authBody=mk("Frame",authCard,{
			Position=UDim2.fromOffset(8,28),
			Size=UDim2.new(1,-16,1,-28),
			BackgroundTransparency=1,
			ZIndex=6
		})

		if not keyOn then
			local launchBtn=mk("TextButton",authBody,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.fromScale(0,.5),
				Size=UDim2.new(1,0,0,34),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=6
			})
			round(launchBtn,10)
			strokeOf(launchBtn)
			hoverBg(launchBtn,C.BG,C.HOV)
			attachButtonSheen(launchBtn,10)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,12,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,8)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local keyWrap=mk("Frame",authBody,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.fromScale(0,.5),
				Size=UDim2.new(1,0,0,68),
				BackgroundTransparency=1,
				ZIndex=6
			})

			local inputWrap=mk("Frame",keyWrap,{
				Position=UDim2.fromOffset(0,0),
				Size=UDim2.new(1,0,0,32),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=6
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
				ZIndex=7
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
				Position=UDim2.fromOffset(0,38),
				Size=UDim2.new(1,0,0,30),
				BackgroundTransparency=1,
				ZIndex=6
			})

			local checkBtn=mk("TextButton",btnsRow,{
				Size=hasGetKey and UDim2.new(.5,-3,1,0) or UDim2.fromScale(1,1),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=6
			})
			round(checkBtn,9)
			strokeOf(checkBtn)
			hoverBg(checkBtn,C.BG,C.HOV)
			attachButtonSheen(checkBtn,9)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,8)
			bindText(checkLbl,{"Check Key","Проверить"})

			if hasGetKey then
				local getBtn=mk("TextButton",btnsRow,{
					Position=UDim2.new(.5,3,0,0),
					Size=UDim2.new(.5,-3,1,0),
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=6
				})
				round(getBtn,9)
				local gStroke=strokeOf(getBtn)
				hoverBg(getBtn,C.BG,C.HOV)
				attachButtonSheen(getBtn,9)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,8)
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

		local logsCard=mk("Frame",leftCol,{
			Position=UDim2.new(0,0,.5,4),
			Size=UDim2.new(1,0,.5,-4),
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

		local socialsScroll=mk("ScrollingFrame",contentWrap,{
			Position=UDim2.new(.5,4,0,0),
			Size=UDim2.new(.5,-4,1,0),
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
		mk("UIListLayout",socialsScroll,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(socialsScroll,Color3.new(0,0,0),12,12)

		local socialsList=wOpts.Socials or ctx.opts.Socials or {
			{
				key="telegram",
				url="https://t.me/onion347",
				handle="t.me/onion347",
				title="Onion Telegram",
				desc={"News about the script and updates","Новости о скрипте и обновлениях"},
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/telegram.png",
				icon=K.SEND,
				tint=rgb(58,168,236),
				bg=rgb(16,32,44)
			},
			{
				key="youtube",
				url="https://youtube.com/@holdokxd",
				handle="@holdokxd",
				title="holdokXD YouTube",
				desc={"YouTube channel with script showcases","YouTube канал с обзорами скриптов"},
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/youtube.png",
				icon=K.YT,
				tint=rgb(232,82,82),
				bg=rgb(44,18,22)
			}
		}

		for idx,s in ipairs(socialsList) do
			local block=mk("Frame",socialsScroll,{
				LayoutOrder=idx,
				Size=UDim2.new(1,0,0,90),
				BackgroundTransparency=1,
				ZIndex=6
			})

			local linkBtn=mk("TextButton",block,{
				Size=UDim2.new(1,0,0,14),
				Position=UDim2.fromOffset(2,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text=s.url or "",
				TextColor3=C.LINK,
				TextSize=10,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Left,
				TextTruncate=Enum.TextTruncate.AtEnd,
				AutoButtonColor=false,
				ZIndex=7
			})

			local scard=mk("Frame",block,{
				Position=UDim2.fromOffset(0,17),
				Size=UDim2.new(1,0,0,73),
				BackgroundColor3=rgb(15,15,18),
				BorderSizePixel=0,
				ZIndex=6
			})
			round(scard,12)
			strokeOf(scard,rgb(32,32,38))

			local iconBox=mk("Frame",scard,{
				Position=UDim2.fromOffset(8,8),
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

			lbl(scard,s.title or "",UDim2.new(1,-52,0,14),UDim2.fromOffset(45,7),C.TXT,11,Enum.Font.GothamSemibold,nil,7)

			local descL=mk("TextLabel",scard,{
				BackgroundTransparency=1,
				Position=UDim2.fromOffset(45,21),
				Size=UDim2.new(1,-52,0,20),
				Text=tr(s.desc or ""),
				TextColor3=C.SUB,
				TextSize=9,
				Font=Enum.Font.Gotham,
				TextWrapped=true,
				TextTruncate=Enum.TextTruncate.AtEnd,
				TextXAlignment=Enum.TextXAlignment.Left,
				TextYAlignment=Enum.TextYAlignment.Top,
				ZIndex=7
			})
			bindText(descL,s.desc or "")

			local joinBtn=mk("TextButton",scard,{
				Position=UDim2.new(0,8,1,-29),
				Size=UDim2.new(1,-16,0,22),
				BackgroundColor3=C.ON,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=7
			})
			round(joinBtn,7)
			attachButtonSheen(joinBtn,7)

			local joinLbl=lbl(joinBtn,tr("Join"),UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,9)
			bindText(joinLbl,"Join")

			local cSeq=0
			local function doCopy()
				if ctx.copyClip(s.url or "") then
					cSeq+=1
					local seq=cSeq
					joinLbl.Text=tr("Copied")
					tw(joinBtn,.14,{BackgroundColor3=rgb(72,224,110)},Enum.EasingStyle.Quad)
					task.delay(1.2,function()
						if seq==cSeq and joinBtn.Parent then
							joinLbl.Text=tr("Join")
							tw(joinBtn,.18,{BackgroundColor3=C.ON},Enum.EasingStyle.Quad)
						end
					end)
				end
			end

			joinBtn.Activated:Connect(doCopy)
			linkBtn.Activated:Connect(doCopy)
		end

		local function hitScroll(pos)
			for _,sc in ipairs({logsScroll,socialsScroll}) do
				local sp,ss=sc.AbsolutePosition,sc.AbsoluteSize
				if pos.X>=sp.X and pos.X<=sp.X+ss.X and pos.Y>=sp.Y and pos.Y<=sp.Y+ss.Y then
					if sc.AbsoluteCanvasSize.Y>ss.Y+2 then return true end
				end
			end
			return false
		end

		frame.InputBegan:Connect(function(i)
			if ctx.isDragging and ctx.isDragging() then return end
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			if hitScroll(i.Position) or not ctx.startDrag then return end
			local startMouse=i.Position
			local startX,startY=winX,winY
			ctx.startDrag(i,function(pos)
				local d=pos-startMouse
				winX=math.floor(startX+d.X+.5)
				winY=math.floor(startY+d.Y+.5)
				frame.Position=UDim2.fromOffset(winX,winY)
			end)
		end)
	end
end
