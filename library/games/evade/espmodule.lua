return function(ctx)
	return function(tab,opts)
		opts=opts or {}
		local elOpts=opts.ElementOpts or {TextSize=11}
		local ratio=opts.Split or .56
		local sec=tab:AddSection(opts.Side or "Full",opts.Title or {"ESP","ESP"})

		local body=sec.Body
		if not body then
			local tmp=sec:AddSubtitle("")
			body=tmp.Parent
			tmp:Destroy()
		end

		local pm=ctx.secMeta[body]

		local splitWrap=ctx.mk("Frame",body,{
			Size=UDim2.new(1,0,0,0),
			BackgroundTransparency=1,
			ZIndex=7
		})

		local leftCol=ctx.mk("Frame",splitWrap,{
			Position=UDim2.fromOffset(0,0),
			Size=UDim2.new(ratio,-6,0,0),
			BackgroundTransparency=1,
			ZIndex=7
		})
		local leftList=ctx.mk("UIListLayout",leftCol,{
			Padding=UDim.new(0,ctx.K.EL_PAD),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		ctx.mk("Frame",splitWrap,{
			Position=UDim2.new(ratio,0,0,2),
			Size=UDim2.new(0,1,1,-4),
			BackgroundColor3=Color3.fromRGB(30,30,34),
			BorderSizePixel=0,
			ZIndex=7
		})

		local rightCol=ctx.mk("Frame",splitWrap,{
			Position=UDim2.new(ratio,7,0,0),
			Size=UDim2.new(1-ratio,-7,0,0),
			BackgroundTransparency=1,
			ZIndex=7
		})
		local rightList=ctx.mk("UIListLayout",rightCol,{
			Padding=UDim.new(0,ctx.K.EL_PAD),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		if pm then
			ctx.secMeta[leftCol]={tab=pm.tab,sec=pm.sec,noSearch=true}
			ctx.secMeta[rightCol]={tab=pm.tab,sec=pm.sec,noSearch=true}
		end

		local function syncSplit()
			local lh=leftList.AbsoluteContentSize.Y
			local rh=rightList.AbsoluteContentSize.Y
			local h=math.max(lh,rh)
			leftCol.Size=UDim2.new(ratio,-6,0,lh)
			rightCol.Size=UDim2.new(1-ratio,-7,0,rh)
			splitWrap.Size=UDim2.new(1,0,0,h)
		end
		leftList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncSplit)
		rightList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncSplit)
		task.defer(syncSplit)

		local leftApi=ctx.attachElements(leftCol,elOpts)
		local rightApi=ctx.attachElements(rightCol,elOpts)

		local masterTgl=nil
		local targetHost=leftApi
		if opts.MasterToggle~=false then
			masterTgl=leftApi:AddToggle(opts.MasterToggle or {"Enable ESP","Включить ESP"},opts.MasterDefault==true,opts.OnMasterToggle,{
				Bindable=opts.MasterBindable~=false,
				Flag=opts.MasterFlag,
				Height=elOpts.Height,
				TextSize=elOpts.TextSize
			})
			targetHost=masterTgl
		end

		local api={
			Section=sec,
			Master=masterTgl,
			Left=leftApi,
			Right=rightApi
		}

		function api:AddTarget(label,o)
			o=o or {}
			local host=o.OutsideMaster and leftApi or targetHost
			local tgl=host:AddToggle(label,o.Default==true,o.OnToggle,{
				Bindable=o.Bindable==true,
				Flag=o.Flag,
				Height=o.Height or elOpts.Height,
				TextSize=o.TextSize or elOpts.TextSize
			})
			local colApi=o.Color and tgl:AddInlineColor(o.Color,o.OnColor,{Title=o.ColorTitle}) or nil
			local optApi=o.Options and tgl:AddInlineDropdown(o.Options,o.DefaultOptions,o.Multi~=false,o.OnOptions,{Title=o.OptionsTitle}) or nil
			local inpApi=o.Input and tgl:AddInlineInput(o.InputPlaceholder,o.InputDefault,o.OnInput,{Title=o.InputTitle}) or nil
			return tgl,colApi,optApi,inpApi
		end

		function api:AddSubtitle(t) return rightApi:AddSubtitle(t) end
		function api:AddLabel(t) return rightApi:AddLabel(t) end
		function api:AddButton(t,cb,o) return rightApi:AddButton(t,cb,o) end
		function api:AddInput(p,cb,o) return rightApi:AddInput(p,cb,o) end
		function api:AddToggle(t,d,cb,o) return rightApi:AddToggle(t,d,cb,o) end
		function api:AddSlider(t,mn,mx,d,cb,o) return rightApi:AddSlider(t,mn,mx,d,cb,o) end
		function api:AddDropdown(t,l,d,m,cb,o) return rightApi:AddDropdown(t,l,d,m,cb,o) end
		function api:AddColorpicker(t,d,cb,o) return rightApi:AddColorpicker(t,d,cb,o) end

		return api
	end
end
