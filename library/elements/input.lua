return function(ctx)
	function ctx.openInputPopup(title,placeholder,initVal,onSave,anchored)
		local C=ctx.C
		ctx.openPopup(title,244,132,function(body)
			local wrap=ctx.mk("Frame",body,{
				Size=UDim2.new(1,0,0,30),
				Position=UDim2.fromOffset(0,2),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=44
			})
			ctx.round(wrap,8)
			ctx.strokeOf(wrap,C.STROKE)

			local tb=ctx.mk("TextBox",wrap,{
				Size=UDim2.new(1,-16,1,0),
				Position=UDim2.fromOffset(8,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text=tostring(initVal or ""),
				PlaceholderText=ctx.tr(placeholder or ""),
				PlaceholderColor3=Color3.fromRGB(102,102,110),
				TextColor3=C.TXT,
				TextSize=12,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Left,
				ClearTextOnFocus=false,
				ZIndex=45
			})

			local saveBtn=ctx.mk("TextButton",body,{
				Size=UDim2.new(1,0,0,28),
				Position=UDim2.fromOffset(0,40),
				BackgroundColor3=Color3.fromRGB(30,30,36),
				BorderSizePixel=0,
				Text="",
				AutoButtonColor=false,
				ZIndex=44
			})
			ctx.round(saveBtn,8)
			ctx.strokeOf(saveBtn,Color3.fromRGB(50,50,56))
			ctx.attachButtonSheen(saveBtn,8)
			ctx.lbl(saveBtn,ctx.tr("Save"),UDim2.fromScale(1,1),UDim2.new(),C.TXT,11,Enum.Font.GothamSemibold,Enum.TextXAlignment.Center,46)

			local function commit()
				local val=tb.Text
				tb:ReleaseFocus()
				ctx.closePopup()
				if onSave then onSave(val) end
			end

			saveBtn.Activated:Connect(commit)
			tb.FocusLost:Connect(function(enter)
				if enter then commit() end
			end)
			task.defer(function()
				if tb.Parent then tb:CaptureFocus() end
			end)
		end,anchored~=false)
	end

	ctx.el.Input=function(parent,placeholder,cb,opts)
		opts=opts or {}
		local h=opts.Height or ctx.K.EL_H
		local r=opts.Radius or 10
		local z=opts.ZIndex or 7
		local ts=opts.TextSize or 12

		local wrap=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,h),
			BackgroundColor3=ctx.C.BG,
			BorderSizePixel=0,
			ZIndex=z
		})
		ctx.round(wrap,r)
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
			TextSize=ts,
			Font=Enum.Font.GothamMedium,
			TextXAlignment=Enum.TextXAlignment.Left,
			ClearTextOnFocus=false,
			ZIndex=z+1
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
