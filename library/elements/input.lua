return function(ctx)
	ctx.el.Input=function(parent,placeholder,cb)
		local wrap=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,ctx.K.EL_H),
			BackgroundColor3=ctx.C.BG,
			BorderSizePixel=0,
			ZIndex=7
		})
		ctx.round(wrap,10)
		ctx.strokeOf(wrap)
		local tb=ctx.mk("TextBox",wrap,{
			Size=UDim2.new(1,-16,1,0),
			Position=UDim2.fromOffset(8,0),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Text="",
			PlaceholderText=ctx.tr(placeholder),
			PlaceholderColor3=Color3.fromRGB(102,102,110),
			TextColor3=ctx.C.TXT,
			TextSize=12,
			Font=Enum.Font.GothamMedium,
			TextXAlignment=Enum.TextXAlignment.Left,
			ClearTextOnFocus=false,
			ZIndex=8
		})
		ctx.bindText(tb,placeholder,"PlaceholderText")
		if cb then tb.FocusLost:Connect(function() cb(tb.Text) end) end
		ctx.regSearch(parent,placeholder,wrap)
		return {
			Box=tb,
			Get=function() return tb.Text end,
			Set=function(_,v) tb.Text=tostring(v or "") end
		}
	end
end
