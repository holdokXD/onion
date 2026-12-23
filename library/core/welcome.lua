return function(ctx)
	local mk,tw,round,strokeOf,lbl,addScrollFade,attachButtonSheen=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.lbl,ctx.addScrollFade,ctx.attachButtonSheen
	local K,C,S=ctx.K,ctx.C,ctx.S
	local tr,bindText=ctx.tr,ctx.bindText
	local vec2,udim2,rgb=Vector2.new,UDim2.new,Color3.fromRGB
	local cos,sin,atan2,deg,clamp=math.cos,math.sin,math.atan2,math.deg,math.clamp

	local function attachParticles(parentContainer,baseZIndex)
		local NUM_NODES,MAX_DIST,nodes,linesPool,rng=38,85,{},{},Random.new()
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
			local speed,angle=rng:NextNumber(14,32),rng:NextNumber(0,math.pi*2)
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

		local uiCanvas=mk("CanvasGroup",backdrop,{
			Size=UDim2.fromScale(1,1),
			BackgroundTransparency=1,
			GroupTransparency=1,
			ZIndex=10
		})

		-- Top-right floating controls (EN/RU + Close)
		local topControls=mk("Frame",uiCanvas,{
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

		-- Center floating stack (no outer menu frame)
		local vp=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,540)
		local stackW=math.min(380,math.max(300,vp.X-36))

		local centerStack=mk("Frame",uiCanvas,{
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
			tw(uiCanvas,.24,{GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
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
				BackgroundColor3=C.ON,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(launchBtn,11)
			attachButtonSheen(launchBtn,11)

			local launchLbl=lbl(launchBtn,tr({"Launch","Запустить"}),UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),13,Enum.Font.GothamBold,Enum.TextXAlignment.Center,15)
			bindText(launchLbl,{"Launch","Запустить"})

			launchBtn.Activated:Connect(finishWelcome)
		else
			local inputWrap=mk("Frame",authWrap,{
				LayoutOrder=1,
				Size=UDim2.new(1,0,0,38),
				BackgroundColor3=rgb(15,15,19),
				BackgroundTransparency=.32,
				BorderSizePixel=0,
				ZIndex=13
			})
			round(inputWrap,11)
			local inputStroke=strokeOf(inputWrap,rgb(52,52,62),1,.35)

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

			keyBox.Focused:Connect(function() tw(inputStroke,.16,{Color=rgb(110,110,130),Transparency=.1},Enum.EasingStyle.Quad) end)
			keyBox.FocusLost:Connect(function() tw(inputStroke,.16,{Color=rgb(52,52,62),Transparency=.35},Enum.EasingStyle.Quad) end)

			local hasGetKey=type(wOpts.KeyUrl)=="string" and wOpts.KeyUrl~=""
			local btnsRow=mk("Frame",authWrap,{
				LayoutOrder=2,
				Size=UDim2.new(1,0,0,36),
				BackgroundTransparency=1,
				ZIndex=13
			})

			local checkBtn=mk("TextButton",btnsRow,{
				Size=hasGetKey and UDim2.new(.56,-4,1,0) or UDim2.fromScale(1,1),
				BackgroundColor3=C.ON,
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=13
			})
			round(checkBtn,11)
			attachButtonSheen(checkBtn,11)

			local checkLbl=lbl(checkBtn,tr({"Check Key","Проверить ключ"}),UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),12,Enum.Font.GothamBold,Enum.TextXAlignment.Center,15)
			bindText(checkLbl,{"Check Key","Проверить ключ"})

			local statusLbl=mk("TextLabel",authWrap,{
				LayoutOrder=3,
				BackgroundTransparency=1,
				Size=UDim2.new(1,0,0,14),
				Text="",
				TextColor3=rgb(235,88,88),
				TextSize=10,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Center,
				Visible=false,
				ZIndex=13
			})

			if hasGetKey then
				local getBtn=mk("TextButton",btnsRow,{
					Position=UDim2.new(.56,4,0,0),
					Size=UDim2.new(.44,-4,1,0),
					BackgroundColor3=rgb(18,18,22),
					BackgroundTransparency=.3,
					BorderSizePixel=0,
					Text="",
					AutoButtonColor=false,
					ZIndex=13
				})
				round(getBtn,11)
				strokeOf(getBtn,rgb(52,52,62),1,.35)
				attachButtonSheen(getBtn,11)

				local getLbl=lbl(getBtn,tr({"Get Key","Получить ключ"}),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,15)
				bindText(getLbl,{"Get Key","Получить ключ"})

				local gSeq=0
				getBtn.Activated:Connect(function()
					if ctx.copyClip(wOpts.KeyUrl) then
						gSeq+=1
						local seq=gSeq
						getLbl.Text=tr({"Copied","Скопировано"})
						statusLbl.Visible=true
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
					statusLbl.Visible=true
					statusLbl.TextColor3=C.ON
					statusLbl.Text=tr({"Access granted","Доступ разрешён"})
					tw(inputStroke,.16,{Color=C.ON,Transparency=.1},Enum.EasingStyle.Quad)
					task.delay(.22,finishWelcome)
				else
					statusLbl.Visible=true
					statusLbl.TextColor3=rgb(235,88,88)
					statusLbl.Text=tr({"Invalid key","Неверный ключ"})
					tw(inputStroke,.14,{Color=rgb(235,88,88),Transparency=.1},Enum.EasingStyle.Quad)
					task.delay(.9,function()
						if inputStroke.Parent then
							tw(inputStroke,.2,{Color=rgb(52,52,62),Transparency=.35},Enum.EasingStyle.Quad)
						end
					end)
				end
			end

			checkBtn.Activated:Connect(trySubmit)
			keyBox.FocusLost:Connect(function(enter)
				if enter then trySubmit() end
			end)
		end

		-- 3. Floating Social Pills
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
				local pill=mk("TextButton",socRow,{
					LayoutOrder=idx,
					Size=UDim2.fromOffset(0,32),
					AutomaticSize=Enum.AutomaticSize.X,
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
					Size=UDim2.fromOffset(0,32),
					AutomaticSize=Enum.AutomaticSize.X,
					BackgroundTransparency=1,
					ZIndex=14
				})
				mk("UIPadding",inner,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,12)})
				mk("UIListLayout",inner,{
					FillDirection=Enum.FillDirection.Horizontal,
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
					Text=s.title or s.handle or "",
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
								pillLbl.Text=s.title or s.handle or ""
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

		tw(uiCanvas,.3,{GroupTransparency=0},Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	end
end
