return function(ctx)
	ctx.el.Label=function(parent,text)
		local curText=text
		local box=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,ctx.K.EL_H),
			BackgroundColor3=ctx.C.BG,
			BorderSizePixel=0,
			ZIndex=7
		})
		ctx.round(box,10)
		ctx.strokeOf(box)
		local l=ctx.mk("TextLabel",box,{
			BackgroundTransparency=1,
			Position=UDim2.fromOffset(10,0),
			Size=UDim2.new(1,-20,1,0),
			Text=ctx.tr(curText),
			TextColor3=ctx.C.TXT,
			TextSize=12,
			Font=Enum.Font.GothamMedium,
			TextWrapped=true,
			TextXAlignment=Enum.TextXAlignment.Left,
			TextYAlignment=Enum.TextYAlignment.Center,
			ZIndex=8
		})
		table.insert(ctx.i18n,function()
			if l.Parent then l.Text=ctx.tr(curText) end
		end)

		local function fit()
			if not box.Parent then return end
			local availW=box.AbsoluteSize.X-20
			if availW<=20 then availW=140 end
			local b=ctx.S.TxtS:GetTextSize(l.Text,12,Enum.Font.GothamMedium,Vector2.new(availW,10000))
			local h=math.max(ctx.K.EL_H,math.ceil(b.Y)+16)
			if box.Size.Y.Offset~=h then
				box.Size=UDim2.new(1,0,0,h)
			end
		end

		l:GetPropertyChangedSignal("Text"):Connect(fit)
		box:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		task.defer(fit)

		ctx.regSearch(parent,text,box)
		return {
			Frame=box,
			Set=function(_,t)
				curText=t
				l.Text=ctx.tr(t)
			end
		}
	end
end
