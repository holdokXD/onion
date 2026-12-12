return function(ctx)
	local mk,tw,round,addSoftGlow=ctx.mk,ctx.tw,ctx.round,ctx.addSoftGlow
	local C,TxtS=ctx.C,ctx.S.TxtS

	local notifyHolder=mk("Frame",ctx.gui,{
		Name="Notifications",
		AnchorPoint=Vector2.new(.5,1),
		Position=UDim2.new(.5,0,1,-10),
		Size=UDim2.new(1,-20,0,260),
		BackgroundTransparency=1,
		ZIndex=60
	})
	ctx.notifyList=mk("UIListLayout",notifyHolder,{
		Padding=UDim.new(0,-2),
		VerticalAlignment=Enum.VerticalAlignment.Bottom,
		HorizontalAlignment=Enum.HorizontalAlignment.Center,
		SortOrder=Enum.SortOrder.LayoutOrder
	})

	ctx.notifyAligns={
		["Bottom Left"]=Enum.HorizontalAlignment.Left,
		["Bottom Right"]=Enum.HorizontalAlignment.Right,
		["Center"]=Enum.HorizontalAlignment.Center
	}

	ctx.notifyPos="Center"
	ctx.loadingCfg=false

	function ctx.notify(msg,dur)
		if ctx.loadingCfg then return end
		local text=ctx.tr(msg)
		dur=math.max(1,tonumber(dur) or 3)
		if text=="" or not ctx.onion.Parent then return end

		local bounds=TxtS:GetTextSize(text,12,Enum.Font.GothamMedium,Vector2.new(400,32))
		local cardW=math.max(48,math.ceil(bounds.X)+26)
		local wrapW=cardW+16
		local wrapH=46

		local ox,oy=0,24
		if ctx.notifyPos=="Bottom Left" then
			ox,oy=-44,0
		elseif ctx.notifyPos=="Bottom Right" then
			ox,oy=44,0
		end

		local wrap=mk("Frame",notifyHolder,{
			Size=UDim2.fromOffset(wrapW,0),
			BackgroundTransparency=1,
			ZIndex=61
		})

		local canvas=mk("CanvasGroup",wrap,{
			Size=UDim2.fromOffset(wrapW,wrapH),
			Position=UDim2.fromOffset(ox,oy),
			BackgroundTransparency=1,
			GroupTransparency=1,
			ZIndex=61
		})

		local card=mk("Frame",canvas,{
			AnchorPoint=Vector2.new(.5,.5),
			Position=UDim2.fromScale(.5,.5),
			Size=UDim2.fromOffset(cardW,32),
			BackgroundColor3=Color3.new(0,0,0),
			BorderSizePixel=0,
			ZIndex=62
		})
		round(card,12)
		addSoftGlow(card,12,true)
		mk("TextLabel",card,{
			BackgroundTransparency=1,
			Size=UDim2.fromScale(1,1),
			Text=text,
			TextColor3=C.TXT,
			TextSize=12,
			Font=Enum.Font.GothamMedium,
			ZIndex=63
		})

		tw(wrap,.24,{Size=UDim2.fromOffset(wrapW,wrapH)})
		tw(canvas,.28,{Position=UDim2.fromOffset(0,0),GroupTransparency=0})

		task.delay(dur,function()
			if not wrap.Parent then return end
			local ex,ey=0,18
			if ctx.notifyPos=="Bottom Left" then
				ex,ey=-36,0
			elseif ctx.notifyPos=="Bottom Right" then
				ex,ey=36,0
			end
			tw(canvas,.22,{Position=UDim2.fromOffset(ex,ey),GroupTransparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			tw(wrap,.22,{Size=UDim2.fromOffset(wrapW,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.In).Completed:Wait()
			if wrap.Parent then wrap:Destroy() end
		end)
	end
	_G.notify=ctx.notify
end
