return function(ctx)
	ctx.el.Button=function(parent,text,cb,opts)
		opts=opts or {}
		local btn=ctx.mk("TextButton",parent,{
			Size=UDim2.new(1,0,0,ctx.K.EL_H),
			BackgroundColor3=ctx.C.BG,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=7
		})
		ctx.round(btn,10)
		ctx.strokeOf(btn)
		ctx.attachButtonSheen(btn,10)
		local tl=ctx.lbl(btn,ctx.tr(text),UDim2.new(1,-16,1,0),UDim2.fromOffset(8,0),ctx.C.TXT,12,Enum.Font.GothamMedium,Enum.TextXAlignment.Center,9)
		ctx.bindText(tl,text)

		local function fire()
			ctx.tw(btn,.08,{BackgroundColor3=Color3.fromRGB(36,36,42)},Enum.EasingStyle.Quad)
			task.delay(.11,function()
				if btn.Parent then ctx.tw(btn,.18,{BackgroundColor3=ctx.C.BG},Enum.EasingStyle.Quad) end
			end)
			if cb then cb() end
		end

		btn.Activated:Connect(fire)
		ctx.regSearch(parent,text,btn)
		if opts.Bindable then
			ctx.regBind(opts.Flag or text,text,"button",fire)
		end

		return {Button=btn,Fire=fire}
	end
end
