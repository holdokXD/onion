return function(ctx)
	local K,C=ctx.K,ctx.C
	local tr,rawKey,lowerU,matchQuery=ctx.tr,ctx.rawKey,ctx.lowerU,ctx.matchQuery

	function ctx.openDropPopup(title,listOrFn,multi,chosenMap,curSel,onPick,anchored)
		ctx.openPopup(title,244,250,function(body)
			local list=type(listOrFn)=="function" and listOrFn() or listOrFn

			local dSearchWrap=ctx.mk("Frame",body,{
				Size=UDim2.new(1,0,0,28),
				BackgroundColor3=C.BG,
				BorderSizePixel=0,
				ZIndex=44
			})
			ctx.round(dSearchWrap,8)
			ctx.strokeOf(dSearchWrap,C.STROKE)

			ctx.mk("ImageLabel",dSearchWrap,{
				AnchorPoint=Vector2.new(0,.5),
				Position=UDim2.new(0,8,.5,0),
				Size=UDim2.fromOffset(11,11),
				BackgroundTransparency=1,
				Image=K.SEARCH,
				ImageColor3=C.SUB,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=45
			})

			local dSearch=ctx.mk("TextBox",dSearchWrap,{
				Size=UDim2.new(1,-30,1,0),
				Position=UDim2.fromOffset(24,0),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Text="",
				PlaceholderText=tr("Search..."),
				PlaceholderColor3=Color3.fromRGB(102,102,110),
				TextColor3=C.TXT,
				TextSize=11,
				Font=Enum.Font.GothamMedium,
				TextXAlignment=Enum.TextXAlignment.Left,
				ClearTextOnFocus=false,
				ZIndex=45
			})

			local sc=ctx.mk("ScrollingFrame",body,{
				Size=UDim2.new(1,0,0,156),
				Position=UDim2.fromOffset(0,36),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				ScrollBarThickness=0,
				AutomaticCanvasSize=Enum.AutomaticSize.Y,
				CanvasSize=UDim2.new(),
				ScrollingDirection=Enum.ScrollingDirection.Y,
				ScrollingEnabled=#list>5,
				ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,
				ZIndex=44
			})
			ctx.mk("UIListLayout",sc,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
			local updateFade=ctx.addScrollFade(sc,Color3.fromRGB(13,13,15),47,12)

			local dEmpty=ctx.lbl(body,":(",UDim2.new(1,0,0,156),UDim2.fromOffset(0,36),C.SUB,28,Enum.Font.GothamBold,Enum.TextXAlignment.Center,44)
			dEmpty.Visible=#list==0

			local rows={}
			for idx,opt in ipairs(list) do
				local ok=rawKey(opt)
				local on=multi and chosenMap[ok]==true or ok==curSel
				local item=ctx.mk("TextButton",sc,{
					LayoutOrder=idx,
					Size=UDim2.new(1,0,0,28),
					BackgroundTransparency=1,
					BorderSizePixel=0,
					Text=tr(opt),
					TextColor3=on and Color3.fromRGB(240,240,245) or C.SUB,
					TextSize=12,
					Font=Enum.Font.GothamMedium,
					TextXAlignment=Enum.TextXAlignment.Left,
					TextTruncate=Enum.TextTruncate.AtEnd,
					AutoButtonColor=false,
					ZIndex=45
				})
				ctx.mk("UIPadding",item,{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
				item.Activated:Connect(function()
					if multi then
						chosenMap[ok]=not chosenMap[ok]
						ctx.tw(item,.15,{TextColor3=chosenMap[ok] and Color3.fromRGB(240,240,245) or C.SUB},Enum.EasingStyle.Quad)
						local out={}
						for _,o in ipairs(list) do
							local k=rawKey(o)
							if chosenMap[k] then table.insert(out,k) end
						end
						if onPick then onPick(out) end
					else
						if onPick then onPick(ok) end
						ctx.closePopup()
					end
				end)
				table.insert(rows,{item=item,opt=opt})
			end

			dSearch:GetPropertyChangedSignal("Text"):Connect(function()
				local q=lowerU(dSearch.Text:gsub("^%s+",""):gsub("%s+$",""))
				local vis=0
				for _,r in ipairs(rows) do
					local show=q=="" or matchQuery(r.opt,q)
					r.item.Visible=show
					if show then vis+=1 end
				end
				sc.ScrollingEnabled=vis>5
				sc.CanvasPosition=Vector2.new(0,0)
				dEmpty.Visible=vis==0
				task.defer(updateFade)
			end)
		end,anchored~=false)
	end

	ctx.el.Dropdown=function(parent,text,listSrc,def,multi,cb,opts)
		opts=opts or {}
		local key=rawKey(opts.Flag~=nil and opts.Flag or text)
		local h=opts.Height or K.EL_H
		local r=opts.Radius or 10
		local z=opts.ZIndex or 7
		local ts=opts.TextSize or 12

		local curSrc=listSrc
		local function getOpts()
			return type(curSrc)=="function" and curSrc() or curSrc
		end

		local sel=not multi and (def and rawKey(def) or (type(curSrc)=="table" and curSrc[1] and rawKey(curSrc[1])) or "None") or nil
		local chosen={}
		if multi and type(def)=="table" then
			for _,v in ipairs(def) do chosen[rawKey(v)]=true end
		end

		local function displayFor(k)
			for _,o in ipairs(getOpts()) do
				if rawKey(o)==k then return tr(o) end
			end
			return tr(k or "None")
		end

		local function summary()
			if not multi then return displayFor(sel) end
			local out={}
			for _,o in ipairs(getOpts()) do
				if chosen[rawKey(o)] then table.insert(out,tr(o)) end
			end
			return #out>0 and table.concat(out,", ") or tr("None")
		end

		local btn=ctx.mk("TextButton",parent,{
			Size=UDim2.new(1,0,0,h),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=z
		})
		ctx.round(btn,r)
		ctx.strokeOf(btn)
		ctx.hoverBg(btn,C.BG,C.HOV)

		local tl=ctx.lbl(btn,tr(text),UDim2.new(.55,-10,1,0),UDim2.fromOffset(10,0),C.TXT,ts,Enum.Font.GothamMedium,nil,z+1)
		ctx.bindText(tl,text)
		local valLbl=ctx.lbl(btn,summary(),UDim2.new(.45,-20,1,0),UDim2.new(.55,0,0,0),C.SUB,math.max(9,ts-1),Enum.Font.GothamMedium,Enum.TextXAlignment.Right,z+1)
		ctx.lbl(btn,"›",UDim2.fromOffset(16,20),UDim2.new(1,-20,.5,-10),C.SUB,17,Enum.Font.GothamBold,Enum.TextXAlignment.Center,z+1)

		table.insert(ctx.i18n,function()
			if valLbl.Parent then valLbl.Text=summary() end
		end)

		local function getSelected()
			if not multi then return sel end
			local out={}
			for _,o in ipairs(getOpts()) do
				local ok=rawKey(o)
				if chosen[ok] then table.insert(out,ok) end
			end
			return out
		end

		local function set(v,fire)
			if multi then
				table.clear(chosen)
				if type(v)=="table" then
					for _,x in ipairs(v) do chosen[rawKey(x)]=true end
				end
				valLbl.Text=summary()
				if fire and cb then cb(getSelected()) end
			else
				sel=v and rawKey(v) or "None"
				valLbl.Text=summary()
				if fire and cb then cb(sel) end
			end
		end

		local function openIt(anchored)
			ctx.openDropPopup(text,getOpts,multi,chosen,sel,function(res)
				if multi then
					valLbl.Text=summary()
					if cb then cb(res) end
				else
					set(res,true)
				end
			end,anchored)
		end

		btn.Activated:Connect(function() openIt(true) end)

		if opts.Flag~=false then
			ctx.cfgReg[key]={get=getSelected,set=function(v) set(v,true) end}
		end
		ctx.regSearch(parent,text,btn)
		if opts.Bindable then
			ctx.regBind(key,text,"dropdown",function() openIt(false) end)
		end

		return {
			Set=function(_,v,fire) set(v,fire~=false) end,
			Get=getSelected,
			Refresh=function(_,newSrc)
				curSrc=newSrc
				valLbl.Text=summary()
			end
		}
	end
end
