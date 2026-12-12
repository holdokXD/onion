return function(ctx)
	function ctx.buildInfoTab()
		local mk,tw,round,strokeOf,lbl,addScrollFade,attachButtonSheen=ctx.mk,ctx.tw,ctx.round,ctx.strokeOf,ctx.lbl,ctx.addScrollFade,ctx.attachButtonSheen
		local K,C,player=ctx.K,ctx.C,ctx.player
		local tr,bindText=ctx.tr,ctx.bindText

		local infoPage=ctx.createTab("Info",false)

		local profileCard=mk("Frame",infoPage,{
			Position=UDim2.fromOffset(1,1),
			Size=UDim2.new(1,-2,0,60),
			BackgroundColor3=Color3.fromRGB(11,11,13),
			BorderSizePixel=0,
			ZIndex=5
		})
		round(profileCard,16)
		strokeOf(profileCard,Color3.fromRGB(30,30,35))

		local avatarImg=mk("ImageLabel",profileCard,{
			AnchorPoint=Vector2.new(0,.5),
			Position=UDim2.new(0,10,.5,0),
			Size=UDim2.fromOffset(40,40),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			Image="",
			ScaleType=Enum.ScaleType.Crop,
			ZIndex=6
		})
		mk("UICorner",avatarImg,{CornerRadius=UDim.new(.5,0)})
		strokeOf(avatarImg,Color3.fromRGB(46,46,54),1,0)

		task.spawn(function()
			for _=1,3 do
				if not avatarImg.Parent then return end
				local ok,url=pcall(ctx.S.Players.GetUserThumbnailAsync,ctx.S.Players,player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
				if ok and type(url)=="string" and url~="" then
					avatarImg.Image=url
					return
				end
				task.wait(.5)
			end
		end)

		local midWrap=mk("Frame",profileCard,{
			Position=UDim2.fromOffset(57,0),
			Size=UDim2.new(1,-95,1,0),
			BackgroundTransparency=1,
			ClipsDescendants=true,
			ZIndex=6
		})

		local row1=mk("Frame",midWrap,{
			Position=UDim2.fromOffset(2,10),
			Size=UDim2.new(1,-4,0,18),
			BackgroundTransparency=1,
			ZIndex=7
		})
		mk("UIListLayout",row1,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,5),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		local dispLbl=mk("TextLabel",row1,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,18),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=player.DisplayName,
			TextColor3=C.TXT,
			TextSize=12,
			Font=Enum.Font.GothamSemibold,
			TextXAlignment=Enum.TextXAlignment.Left,
			TextTruncate=Enum.TextTruncate.AtEnd,
			ZIndex=7
		})

		local userLbl=mk("TextLabel",row1,{
			LayoutOrder=2,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,16),
			AutomaticSize=Enum.AutomaticSize.X,
			Text="@"..player.Name,
			TextColor3=C.SUB,
			TextSize=10,
			Font=Enum.Font.GothamMedium,
			TextXAlignment=Enum.TextXAlignment.Left,
			TextTruncate=Enum.TextTruncate.AtEnd,
			ZIndex=7
		})

		local execName=ctx.getExec()

		local metaPill=mk("Frame",midWrap,{
			Position=UDim2.fromOffset(2,32),
			Size=UDim2.fromOffset(0,18),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			ZIndex=7
		})
		round(metaPill,6)
		strokeOf(metaPill,C.STROKE,1,.15)
		mk("UIPadding",metaPill,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7)})
		mk("UIListLayout",metaPill,{
			FillDirection=Enum.FillDirection.Horizontal,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,6),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		local roleLbl=mk("TextLabel",metaPill,{
			LayoutOrder=1,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,16),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=ctx.isCreator and "Creator" or "User",
			TextColor3=ctx.isCreator and C.ON or C.SUB,
			TextSize=9,
			Font=Enum.Font.GothamSemibold,
			ZIndex=8
		})

		ctx.setRoleDisplay=function(title,colHex)
			if roleLbl and roleLbl.Parent then
				roleLbl.Text=tostring(title or (ctx.isCreator and "Creator" or "User"))
				roleLbl.TextColor3=ctx.hexCol(colHex,ctx.isCreator and C.ON or C.SUB)
			end
		end

		mk("Frame",metaPill,{
			LayoutOrder=2,
			Size=UDim2.fromOffset(1,9),
			BackgroundColor3=Color3.fromRGB(48,48,54),
			BorderSizePixel=0,
			ZIndex=8
		})

		local execLbl=mk("TextLabel",metaPill,{
			LayoutOrder=3,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,16),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=execName or tr("Unknown"),
			TextColor3=C.DIM,
			TextSize=9,
			Font=Enum.Font.GothamMedium,
			ZIndex=8
		})
		if not execName then bindText(execLbl,"Unknown") end

		mk("Frame",metaPill,{
			LayoutOrder=4,
			Size=UDim2.fromOffset(1,9),
			BackgroundColor3=Color3.fromRGB(48,48,54),
			BorderSizePixel=0,
			ZIndex=8
		})

		local idLbl=mk("TextLabel",metaPill,{
			LayoutOrder=5,
			BackgroundTransparency=1,
			Size=UDim2.fromOffset(0,16),
			AutomaticSize=Enum.AutomaticSize.X,
			Text=tostring(player.UserId),
			TextColor3=C.DIM,
			TextSize=9,
			Font=Enum.Font.GothamMedium,
			ZIndex=8
		})

		local eyeBtn=mk("TextButton",profileCard,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-8,.5,0),
			Size=UDim2.fromOffset(26,26),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=7
		})

		local eyeIcon=mk("ImageLabel",eyeBtn,{
			AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(.5,.5),
			Size=UDim2.fromOffset(15,15),
			BackgroundTransparency=1,
			Image=K.EYE,
			ImageColor3=C.SUB,
			ScaleType=Enum.ScaleType.Fit,
			ZIndex=8
		})

		local hideNick=false
		local function syncNickText()
			dispLbl.Text=hideNick and K.TITLE or player.DisplayName
			userLbl.Text=hideNick and tr("The best channel") or ("@"..player.Name)
			idLbl.Text=hideNick and "******" or tostring(player.UserId)
		end

		local function setHideNick(v)
			hideNick=v==true
			syncNickText()
			eyeIcon.Image=hideNick and K.EYE_OFF or K.EYE
			tw(eyeIcon,.15,{ImageColor3=hideNick and C.TXT or C.SUB},Enum.EasingStyle.Quad)
		end

		eyeBtn.MouseEnter:Connect(function() tw(eyeIcon,.14,{ImageColor3=C.TXT},Enum.EasingStyle.Quad) end)
		eyeBtn.MouseLeave:Connect(function() tw(eyeIcon,.14,{ImageColor3=hideNick and C.TXT or C.SUB},Enum.EasingStyle.Quad) end)
		table.insert(ctx.i18n,function()
			if userLbl.Parent then syncNickText() end
		end)
		eyeBtn.Activated:Connect(function() setHideNick(not hideNick) end)

		ctx.cfgReg["HideNick"]={
			get=function() return hideNick end,
			set=function(v) setHideNick(v) end
		}

		local logsCard=mk("Frame",infoPage,{
			Position=UDim2.fromOffset(1,69),
			Size=UDim2.new(.5,-5,1,-71),
			BackgroundColor3=Color3.fromRGB(11,11,13),
			BorderSizePixel=0,
			ClipsDescendants=true,
			ZIndex=5
		})
		round(logsCard,16)
		strokeOf(logsCard,Color3.fromRGB(30,30,35))

		local logsTitle=lbl(logsCard,tr("Changelog"),UDim2.new(1,-20,0,18),UDim2.fromOffset(10,5),C.SUB,11,Enum.Font.GothamSemibold,nil,7)
		bindText(logsTitle,"Changelog")

		mk("Frame",logsCard,{
			Size=UDim2.new(1,-20,0,1),
			Position=UDim2.fromOffset(10,27),
			BackgroundColor3=Color3.fromRGB(26,26,30),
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
		addScrollFade(logsScroll,Color3.fromRGB(11,11,13),12,12)

		local LOGS=ctx.opts.Changelog or {
			{ver="v1.4",text="Added Info tab with profile card, privacy toggle, details & changelog"},
			{ver="v1.3",text="Added toggle sub-elements, swipe toggle & button sheen effect"},
			{ver="v1.2",text="Added popup binds manager with rename, size & opacity controls"},
			{ver="v1.1",text="Added corner resize, soft shadows, scroll fade & always-on search"},
			{ver="v1.0",text="Initial Onion GUI release with configs, notify & colorpicker"}
		}

		for idx,entry in ipairs(LOGS) do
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
				Text=entry.ver,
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

		local socialsScroll=mk("ScrollingFrame",infoPage,{
			Position=UDim2.new(.5,4,0,69),
			Size=UDim2.new(.5,-5,1,-71),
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

		local SOCIALS=ctx.opts.Socials or {
			{
				key="telegram",
				url="https://t.me/onion347",
				handle="t.me/onion347",
				title="Onion Telegram",
				desc="News about the script and updates",
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/telegram.png",
				icon=K.SEND,
				tint=Color3.fromRGB(58,168,236),
				bg=Color3.fromRGB(16,32,44)
			},
			{
				key="youtube",
				url="https://youtube.com/@holdokxd",
				handle="@holdokxd",
				title="holdokXD YouTube",
				desc="YouTube channel with script showcases",
				image="https://github.com/holdokXD/roblox/blob/main/library/image/media/youtube.png",
				icon=K.YT,
				tint=Color3.fromRGB(232,82,82),
				bg=Color3.fromRGB(44,18,22)
			}
		}

		for idx,s in ipairs(SOCIALS) do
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
				Text=s.url,
				TextColor3=C.LINK,
				TextSize=10,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Left,
				TextTruncate=Enum.TextTruncate.AtEnd,
				AutoButtonColor=false,
				ZIndex=7
			})

			local card=mk("Frame",block,{
				Position=UDim2.fromOffset(0,17),
				Size=UDim2.new(1,0,0,73),
				BackgroundColor3=Color3.fromRGB(15,15,18),
				BorderSizePixel=0,
				ZIndex=6
			})
			round(card,12)
			strokeOf(card,Color3.fromRGB(32,32,38))

			local iconBox=mk("Frame",card,{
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
				AnchorPoint=Vector2.new(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.fromOffset(15,15),
				BackgroundTransparency=1,
				Image=s.icon or "",
				ImageColor3=s.tint or C.TXT,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=8
			})

			if s.image then
				ctx.loadCustomImg(iconImg,s.image,"social_"..(s.key or idx),function()
					iconImg.Size=UDim2.fromScale(1,1)
					iconImg.ScaleType=Enum.ScaleType.Crop
					iconImg.ImageColor3=Color3.new(1,1,1)
					round(iconImg,8)
					iconBox.BackgroundTransparency=1
					iconStroke.Transparency=1
				end)
			end

			lbl(card,s.title,UDim2.new(1,-52,0,14),UDim2.fromOffset(45,7),C.TXT,11,Enum.Font.GothamSemibold,nil,7)

			local descL=mk("TextLabel",card,{
				BackgroundTransparency=1,
				Position=UDim2.fromOffset(45,21),
				Size=UDim2.new(1,-52,0,20),
				Text=tr(s.desc),
				TextColor3=C.SUB,
				TextSize=9,
				Font=Enum.Font.Gotham,
				TextWrapped=true,
				TextTruncate=Enum.TextTruncate.AtEnd,
				TextXAlignment=Enum.TextXAlignment.Left,
				TextYAlignment=Enum.TextYAlignment.Top,
				ZIndex=7
			})
			bindText(descL,s.desc)

			local joinBtn=mk("TextButton",card,{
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
				if ctx.copyClip(s.url) then
					cSeq+=1
					local seq=cSeq
					joinLbl.Text=tr("Copied")
					tw(joinBtn,.14,{BackgroundColor3=Color3.fromRGB(72,224,110)},Enum.EasingStyle.Quad)
					ctx.notify(tr("Copied: ")..(s.handle or s.url),2)
					task.delay(1.2,function()
						if seq==cSeq and joinBtn.Parent then
							joinLbl.Text=tr("Join")
							tw(joinBtn,.18,{BackgroundColor3=C.ON},Enum.EasingStyle.Quad)
						end
					end)
				else
					ctx.notify("Clipboard not supported",2)
				end
			end

			joinBtn.Activated:Connect(doCopy)
			linkBtn.Activated:Connect(doCopy)
		end
	end
end
