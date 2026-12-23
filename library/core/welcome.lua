return function(ctx)
	local mk,tw,round,strokeOf,addSoftGlow,lbl,addScrollFade,attachButtonSheen=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.addSoftGlow,ctx.lbl,ctx.addScrollFade,ctx.attachButtonSheen
	local K,C,S=ctx.K,ctx.C,ctx.S
	local tr,bindText=ctx.tr,ctx.bindText
	local vec2,udim2,rgb=Vector2.new,UDim2.new,Color3.fromRGB
	local cos,sin,atan2,deg,clamp=math.cos,math.sin,math.atan2,math.deg,math.clamp

	local function attachParticles(parentContainer,baseZIndex)
		local NUM_NODES,MAX_DIST,nodes,linesPool,rng=35,80,{},{},Random.new()
		baseZIndex=baseZIndex or parentContainer.ZIndex

		for i=1,NUM_NODES do
			local sz=rng:NextNumber(1.5,3)
			local dot=mk("Frame",parentContainer,{
				Size=udim2(0,sz,0,sz),
				AnchorPoint=vec2(.5,.5),
				BackgroundColor3=rgb(255,255,255),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				ZIndex=baseZIndex
			})
			mk("UICorner",dot,{CornerRadius=UDim.new(1,0)})
			local speed,angle=rng:NextNumber(15,35),rng:NextNumber(0,math.pi*2)
			nodes[i]={
				frame=dot,
				pos=vec2(rng:NextNumber(0,1),rng:NextNumber(0,1)),
				vel=vec2(cos(angle)*speed,sin(angle)*speed),
				maxAlpha=rng:NextNumber(.35,.8),
				offset=rng:NextNumber(0,50),
				spd=rng:NextNumber(2,5),
				screenPos=vec2(0,0)
			}
		end

		local function getLine(idx)
			if not linesPool[idx] then
				linesPool[idx]=mk("Frame",parentContainer,{
					AnchorPoint=vec2(.5,.5),
					BackgroundColor3=rgb(220,230,255),
					BorderSizePixel=0,
					ZIndex=baseZIndex
				})
			end
			return linesPool[idx]
		end

		local globalFade,timeAcc,isDestroyed,conn=1,0,false,nil
		conn=S.RS.RenderStepped:Connect(function(dt)
			if isDestroyed or not parentContainer.Parent then
				if conn then conn:Disconnect() end
				return
			end
			timeAcc+=dt
			local w,h=parentContainer.AbsoluteSize.X,parentContainer.AbsoluteSize.Y
			if w<=0 or h<=0 then return end

			for i=1,#nodes do
				local n=nodes[i]
				local px,py=n.pos.X*w+n.vel.X*dt,n.pos.Y*h+n.vel.Y*dt
				if px<0 or px>w then n.vel=vec2(-n.vel.X,n.vel.Y) px=clamp(px,0,w) end
				if py<0 or py>h then n.vel=vec2(n.vel.X,-n.vel.Y) py=clamp(py,0,h) end
				n.pos,n.screenPos=vec2(px/w,py/h),vec2(px,py)
				n.frame.Position=udim2(0,px,0,py)
				n.frame.BackgroundTransparency=1-(n.maxAlpha*(.6+((sin(timeAcc*n.spd+n.offset)+1)/2)*.4)*globalFade)
			end

			local lineIdx=0
			for i=1,#nodes do
				local p1=nodes[i].screenPos
				for j=i+1,#nodes do
					local p2=nodes[j].screenPos
					local diff=p2-p1
					local dist=diff.Magnitude
					if dist<MAX_DIST then
						lineIdx+=1
						local line=getLine(lineIdx)
						line.Size=udim2(0,dist,0,1)
						line.Position=udim2(0,(p1.X+p2.X)/2,0,(p1.Y+p2.Y)/2)
						line.Rotation=deg(atan2(diff.Y,diff.X))
						line.BackgroundTransparency=1-((1-(dist/MAX_DIST))*.25*globalFade)
						line.Visible=true
					end
				end
			end
			for k=lineIdx+1,#linesPool do
				linesPool[k].Visible=false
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

		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
		local cardW=math.min(540,math.max(360,vp.X-28))
		local cardH=math.min(340,math.max(270,vp.Y-28))

		local canvas=mk("CanvasGroup",backdrop,{
			AnchorPoint=vec2(.5,.5),
			Position=UDim2.fromScale(.5,.5),
			Size=UDim2.fromOffset(cardW+K.PAD*2,cardH+K.PAD*2),
			BackgroundTransparency=1,
			GroupTransparency=1,
			ZIndex=10
		})

		local card=mk("Frame",canvas,{
			AnchorPoint=vec2(.5,.5),
			Position=UDim2.fromScale(.5,.5),
			Size=UDim2.fromOffset(cardW,cardH),
			BackgroundColor3=rgb(11,11,13),
			BorderSizePixel=0,
			Active=true,
			ZIndex=11
		})
		round(card,20)
		addSoftGlow(card,20,true)

		-- Header
		local hdr=mk("Frame",card,{
			Size=UDim2.new(1,0,0,42),
			BackgroundTransparency=1,
			ZIndex=12
		})

		local titleWrap=mk("Frame",hdr,{
			Position=UDim2.fromOffset(16,0),
			Size=UDim2.new(1,-160,1,0),
			BackgroundTransparency=1,
			ZIndex=12
		})
		mk("UIListLayout",titleWrap,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,8),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		mk("TextLabel",titleWrap,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,22),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=wOpts.Title or K.TITLE,
			TextColor3=rgb(238,238,242),
			TextSize=14,
			Font=Enum.Font.GothamBold,
			TextXAlignment=Enum.TextXAlignment.Left,
			ZIndex=13
		})

		local verPill=mk("Frame",titleWrap,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(0,18),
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
			Size=UDim2.fromOffset(0,18),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=K.VER,
			TextColor3=C.ON,
			TextSize=10,
			Font=Enum.Font.GothamSemibold,
			ZIndex=14
		})

		-- Language Switcher (EN / RU)
		local langWrap=mk("Frame",hdr,{
			AnchorPoint=vec2(1,.5),
			Position=UDim2.new(1,-42,.5,0),
			Size=UDim2.fromOffset(74,24),
			BackgroundColor3=rgb(17,17,20),
			BorderSizePixel=0,
			ZIndex=13
		})
		round(langWrap,8)
		strokeOf(langWrap,C.STROKE,1,.15)

		local langInd=mk("Frame",langWrap,{
			Position=ctx.lang=="Русский" and UDim2.fromOffset(38,2) or UDim2.fromOffset(2,2),
			Size=UDim2.fromOffset(34,20),
			BackgroundColor3=rgb(34,34,40),
			BorderSizePixel=0,
			ZIndex=14
		})
		round(langInd,6)

		local enBtn=mk("TextButton",langWrap,{
			Size=UDim2.fromOffset(36,24),
			Position=UDim2.fromOffset(0,0),
			BackgroundTransparency=1,
			Text="EN",
			TextColor3=ctx.lang=="Русский" and C.SUB or C.TXT,
			TextSize=10,
			Font=Enum.Font.GothamBold,
			AutoButtonColor=false,
			ZIndex=15
		})

		local ruBtn=mk("TextButton",langWrap,{
			Size=UDim2.fromOffset(36,24),
			Position=UDim2.fromOffset(38,0),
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
			tw(langInd,.2,{Position=isRu and UDim2.fromOffset(38,2) or UDim2.fromOffset(2,2)})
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
			ZIndex=13
		})
		closeBtn.MouseEnter:Connect(function() tw(closeBtn,.15,{TextColor3=C.TXT},Enum.EasingStyle.Quad) end)
		closeBtn.MouseLeave:Connect(function() tw(closeBtn,.15,{TextColor3=C.SUB},Enum.EasingStyle.Quad) end)

		mk("Frame",card,{
			Size=UDim2.new(1,-24,0,1),
			Position=UDim2.fromOffset(12,42),
			BackgroundColor3=rgb(28,28,33),
			BorderSizePixel=0,
			ZIndex=12
		})

		local body=mk("Frame",card,{
			Position=UDim2.fromOffset(12,50),
			Size=UDim2.new(1,-24,1,-62),
			BackgroundTransparency=1,
			ZIndex=12
		})

		-- Left: Changelog / Logs
		local logsBox=mk("Frame",body,{
			Size=UDim2.new(.48,-4,1,0),
			BackgroundColor3=rgb(15,15,18),
			BorderSizePixel=0,
			ClipsDescendants=true,
			ZIndex=12
		})
		round(logsBox,14)
		strokeOf(logsBox,rgb(30,30,36))

		local logsTitle=lbl(logsBox,tr({"Changelog","Логи"}),UDim2.new(1,-20,0,20),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,13)
		bindText(logsTitle,{"Changelog","Логи"})

		mk("Frame",logsBox,{
			Size=UDim2.new(1,-20,0,1),
			Position=UDim2.fromOffset(10,28),
			BackgroundColor3=rgb(26,26,31),
			BorderSizePixel=0,
			ZIndex=13
		})

		local logsScroll=mk("ScrollingFrame",logsBox,{
			Position=UDim2.fromOffset(0,29),
			Size=UDim2.new(1,0,1,-29),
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
		mk("UIListLayout",logsScroll,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(logsScroll,rgb(15,15,18),16,12)

		local logsList=wOpts.Changelog or ctx.opts.Changelog or {}
		if #logsList==0 then
			local emptyL=lbl(logsScroll,tr({"No changelog entries yet","Логов пока нет"}),UDim2.new(1,0,0,20),UDim2.new(),C.DIM,10,Enum.Font.GothamMedium,Enum.TextXAlignment.Center,14)
			bindText(emptyL,{"No changelog entries yet","Логов пока нет"})
		else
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

		-- Right column: Socials (top) + Key System / Launch (bottom)
		local rightCol=mk("Frame",body,{
			Position=UDim2.new(.48,4,0,0),
			Size=UDim2.new(.52,-4,1,0),
			BackgroundTransparency=1,
			ZIndex=12
		})

		local keyOn=wOpts.KeySystem==true
		local authH=keyOn and 126 or 58

		local socialsScroll=mk("ScrollingFrame",rightCol,{
			Size=UDim2.new(1,0,1,-(authH+8)),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			ScrollBarThickness=0,
			AutomaticCanvasSize=Enum.AutomaticSize.Y,
			CanvasSize=UDim2.new(),
			ScrollingDirection=Enum.ScrollingDirection.Y,
			ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
			ZIndex=12
		})
		mk("UIPadding",socialsScroll,{PaddingTop=UDim.new(0,1),PaddingBottom=UDim.new(0,2),PaddingLeft=UDim.new(0,1),PaddingRight=UDim.new(0,1)})
		mk("UIListLayout",socialsScroll,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
		addScrollFade(socialsScroll,rgb(11,11,13),16,10)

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
			local scard=mk("Frame",socialsScroll,{
				LayoutOrder=idx,
				Size=UDim2.new(1,0,0,54),
				BackgroundColor3=rgb(15,15,18),
				BorderSizePixel=0,
				ZIndex=13
			})
			round(scard,12)
			strokeOf(scard,rgb(30,30,36))

			local iconBox=mk("Frame",scard,{
				AnchorPoint=vec2(0,.5),
				Position=UDim2.new(0,8,.5,0),
				Size=UDim2.fromOffset(32,32),
				BackgroundColor3=s.bg or C.BG,
				BorderSizePixel=0,
				ClipsDescendants=true,
				ZIndex=14
			})
			round(iconBox,8)
			local iconStroke=strokeOf(iconBox,s.tint or C.SUB,1,.7)

			local iconImg=mk("ImageLabel",iconBox,{
				AnchorPoint=vec2(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.fromOffset(16,16),
				BackgroundTransparency=1,
				Image=s.icon or "",
				ImageColor3=s.tint or C.TXT,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=15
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

			lbl(scard,s.title or "",UDim2.new(1,-114,0,15),UDim2.fromOffset(48,10),C.TXT,11,Enum.Font.GothamSemibold,nil,14)
			lbl(scard,s.handle or s.url or "",UDim2.new(1,-114,0,13),UDim2.fromOffset(48,27),C.LINK,9,Enum.Font.GothamMedium,nil,14)

			local joinBtn=mk("TextButton",scard,{
				AnchorPoint=vec2(1,.5),
				Position=UDim2.new(1,-8,.5,0),
				Size=UDim2.fromOffset(58,24),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=14
			})
			round(joinBtn,7)
			strokeOf(joinBtn,C.STROKE)
			attachButtonSheen(joinBtn,7)

			local joinLbl=lbl(joinBtn,tr({"Join","Перейти"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,10,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,16)
			bindText(joinLbl,{"Join","Перейти"})

			local cSeq=0
			joinBtn.Activated:Connect(function()
				if ctx.copyClip(s.url or "") then
					cSeq+=1
					local seq=cSeq
					joinLbl.Text=tr({"Copied","Скопировано"})
					tw(joinBtn,.14,{BackgroundColor3=C.ON},Enum.EasingStyle.Quad)
					task.delay(1.2,function()
						if seq==cSeq and joinBtn.Parent then
							joinLbl.Text=tr({"Join","Перейти"})
							tw(joinBtn,.18,{BackgroundColor3=C.BG},Enum.EasingStyle.Quad)
						end
					end)
				end
			end)
		end

		-- Bottom Auth / Launch Card
		local authCard=mk("Frame",rightCol,{
			AnchorPoint=vec2(0,1),
			Position=UDim2.fromScale(0,1),
			Size=UDim2.new(1,0,0,authH),
			BackgroundColor3=rgb(15,15,18),
			BorderSizePixel=0,
			ZIndex=13
		})
		round(authCard,14)
		strokeOf(authCard,rgb(30,30,36))

		local doneFlag=false
		local function finishWelcome()
			if doneFlag then return end
			doneFlag=true
			tw(canvas,.24,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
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

		if not keyOn then
			local launchBtn=mk("TextButton",authCard,{
				AnchorPoint=vec2(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.new(1,-16,0,36),
				BackgroundColor3=C.ON,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=14
			})
			round(launchBtn,10)
			attachButtonSheen(launchBtn,10)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),12,Enum.Font.GothamBold,Enum.TextXAlignment.Center,16)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local keyTitle=lbl(authCard,tr({"Key System","Ключ-система"}),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,6),C.SUB,11,Enum.Font.GothamSemibold,nil,14)
			bindText(keyTitle,{"Key System","Ключ-система"})

			local statusLbl=lbl(authCard,"",UDim2.new(1,-110,0,18),UDim2.fromOffset(100,6),rgb(235,88,88),10,Enum.Font.GothamMedium,Enum.TextXAlignment.Right,14)

			local inputWrap=mk("Frame",authCard,{
				Position=UDim2.fromOffset(10,28),
				Size=UDim2.new(1,-20,0,34),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=14
			})
			round(inputWrap,9)
			local inputStroke=strokeOf(inputWrap,C.STROKE)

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
				TextXAlignment=Enum.TextXAlignment.Left,
				ClearTextOnFocus=false,
				ZIndex=15
			})
			bindText(keyBox,{"Enter key...","Введите ключ..."},"PlaceholderText")

			keyBox.Focused:Connect(function() tw(inputStroke,.16,{Color=rgb(82,82,96)},Enum.EasingStyle.Quad) end)
			keyBox.FocusLost:Connect(function() tw(inputStroke,.16,{Color=C.STROKE},Enum.EasingStyle.Quad) end)

			local hasGetKey=type(wOpts.KeyUrl)=="string" and wOpts.KeyUrl~=""
			local checkBtn=mk("TextButton",authCard,{
				Position=UDim2.fromOffset(10,70),
				Size=hasGetKey and UDim2.new(.54,-13,0,34) or UDim2.new(1,-20,0,34),
				BackgroundColor3=C.ON,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=14
			})
			round(checkBtn,9)
			attachButtonSheen(checkBtn,9)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить ключ"}),UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),11,Enum.Font.GothamBold,Enum.TextXAlignment.Center,16)
			bindText(checkLbl,{"Check Key","Проверить ключ"})

			if hasGetKey then
				local getBtn=mk("TextButton",authCard,{
					Position=UDim2.new(.54,3,0,70),
					Size=UDim2.new(.46,-13,0,34),
					BackgroundColor3=C.BG,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=14
				})
				round(getBtn,9)
				strokeOf(getBtn,C.STROKE)
				attachButtonSheen(getBtn,9)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,16)
				bindText(getLbl,{"Get Key","Получить ключ"})

				local gSeq=0
				getBtn.Activated:Connect(function()
					if ctx.copyClip(wOpts.KeyUrl) then
						gSeq+=1
						local seq=gSeq
						getLbl.Text=tr({"Copied","Скопировано"})
						statusLbl.TextColor3=C.ON
						statusLbl.Text=tr({"Link copied","Ссылка скопирована"})
						task.delay(1.4,function()
							if seq==gSeq and getBtn.Parent then
								getLbl.Text=tr({"Get Key","Получить ключ"})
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

			local function trySubmit()
				local raw=keyBox.Text:gsub("^%s+",""):gsub("%s+$","")
				if validateKey(raw) then
					if wOpts.SaveKey~=false and ctx.hasFS and raw~="" then
						ctx.ensureFolder(K.CFG_DIR)
						pcall(writefile,keyFile,raw)
					end
					statusLbl.TextColor3=C.ON
					statusLbl.Text=tr({"Access granted","Доступ разрешён"})
					tw(inputStroke,.16,{Color=C.ON},Enum.EasingStyle.Quad)
					task.delay(.25,finishWelcome)
				else
					statusLbl.TextColor3=rgb(235,88,88)
					statusLbl.Text=tr({"Invalid key","Неверный ключ"})
					tw(inputStroke,.14,{Color=rgb(235,88,88)},Enum.EasingStyle.Quad)
					task.delay(.9,function()
						if inputStroke.Parent then
							tw(inputStroke,.2,{Color=C.STROKE},Enum.EasingStyle.Quad)
						end
					end)
				end
			end

			checkBtn.Activated:Connect(trySubmit)
			keyBox.FocusLost:Connect(function(enter)
				if enter then trySubmit() end
			end)
		end

		tw(canvas,.28,{GroupTransparency=0},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	end
end
