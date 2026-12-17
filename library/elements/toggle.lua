return function(ctx)
	ctx.el.Toggle=function(parent,text,def,cb,opts)
		opts=opts or {}
		local key=ctx.rawKey(opts.Flag~=nil and opts.Flag or text)
		local state=def==true
		local K,C=ctx.K,ctx.C
		local elH=opts.Height or K.EL_H
		local r=opts.Radius or 10
		local z=opts.ZIndex or 7
		local ts=opts.TextSize or 12

		local wrap=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,elH),
			BackgroundTransparency=1,
			ZIndex=z
		})

		local row=ctx.mk("TextButton",wrap,{
			Size=UDim2.new(1,0,0,elH),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=z
		})
		ctx.round(row,r)
		ctx.strokeOf(row)
		local tl=ctx.lbl(row,ctx.tr(text),UDim2.new(1,-56,1,0),UDim2.fromOffset(10,0),C.TXT,ts,Enum.Font.GothamMedium,nil,z+1)
		ctx.bindText(tl,text)

		local track=ctx.mk("Frame",row,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-10,.5,0),
			Size=UDim2.fromOffset(36,20),
			BackgroundColor3=state and C.ON or C.OFF,
			BorderSizePixel=0,
			ZIndex=z+1
		})
		ctx.round(track,10)

		local knob=ctx.mk("Frame",track,{
			AnchorPoint=Vector2.new(0,.5),
			Position=state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0),
			Size=UDim2.fromOffset(16,16),
			BackgroundColor3=C.KNOB,
			BorderSizePixel=0,
			ZIndex=z+2
		})
		ctx.round(knob,8)

		local addonWrap=ctx.mk("Frame",row,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-50,.5,0),
			Size=UDim2.fromOffset(0,20),
			AutomaticSize=Enum.AutomaticSize.X,
			BackgroundTransparency=1,
			ZIndex=z+2
		})
		local addonList=ctx.mk("UIListLayout",addonWrap,{
			FillDirection=Enum.FillDirection.Horizontal,
			HorizontalAlignment=Enum.HorizontalAlignment.Right,
			VerticalAlignment=Enum.VerticalAlignment.Center,
			Padding=UDim.new(0,4),
			SortOrder=Enum.SortOrder.LayoutOrder
		})

		local function syncTitleW()
			local w=addonList.AbsoluteContentSize.X
			tl.Size=UDim2.new(1,-(54+(w>0 and w+4 or 0)),1,0)
		end
		addonList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncTitleW)

		local function hitAddon(pos)
			if addonList.AbsoluteContentSize.X<=0 then return false end
			local p,s=addonWrap.AbsolutePosition,addonWrap.AbsoluteSize
			return pos.X>=p.X-2 and pos.X<=p.X+s.X+2 and pos.Y>=p.Y-4 and pos.Y<=p.Y+s.Y+4
		end

		local subWrap=ctx.mk("Frame",wrap,{
			Position=UDim2.fromOffset(-2,elH),
			Size=UDim2.new(1,4,0,0),
			BackgroundTransparency=1,
			ClipsDescendants=true,
			Visible=false,
			ZIndex=z
		})

		local subBody=ctx.mk("Frame",subWrap,{
			Position=UDim2.fromOffset(2,0),
			Size=UDim2.new(1,-4,0,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=z
		})
		ctx.mk("UIPadding",subBody,{PaddingTop=UDim.new(0,K.EL_PAD),PaddingBottom=UDim.new(0,2)})
		local subList=ctx.mk("UIListLayout",subBody,{Padding=UDim.new(0,K.EL_PAD),SortOrder=Enum.SortOrder.LayoutOrder})

		local pm=ctx.secMeta[parent]
		if pm then
			ctx.secMeta[subBody]={tab=pm.tab,sec=pm.sec,noSearch=true}
		end

		local wrapTween,subTween,subSeq=nil,nil,0
		local function updateSub(anim)
			subSeq+=1
			local seq=subSeq
			local hasSub=subList.AbsoluteContentSize.Y>0
			local openSub=state and hasSub
			local targetSubH=openSub and (subList.AbsoluteContentSize.Y+K.EL_PAD+2) or 0
			local targetWrapH=openSub and (elH+subList.AbsoluteContentSize.Y+K.EL_PAD) or elH
			if wrapTween then wrapTween:Cancel() wrapTween=nil end
			if subTween then subTween:Cancel() subTween=nil end
			if openSub then subWrap.Visible=true end
			if anim then
				subTween=ctx.tw(subWrap,.22,{Size=UDim2.new(1,4,0,targetSubH)})
				wrapTween=ctx.tw(wrap,.22,{Size=UDim2.new(1,0,0,targetWrapH)})
				if not openSub then
					subTween.Completed:Connect(function()
						if seq==subSeq and not state and subWrap.Parent then
							subWrap.Visible=false
						end
					end)
				end
			else
				subWrap.Size=UDim2.new(1,4,0,targetSubH)
				wrap.Size=UDim2.new(1,0,0,targetWrapH)
				subWrap.Visible=openSub
			end
		end

		subList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			updateSub(false)
		end)

		local function set(v,fire)
			state=v==true
			ctx.tw(track,.2,{BackgroundColor3=state and C.ON or C.OFF})
			ctx.tw(knob,.2,{Position=state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0)})
			updateSub(true)
			if opts.Bindable then ctx.syncBindState(key) end
			if fire and cb then cb(state) end
		end

		row.InputBegan:Connect(function(i)
			if ctx.isDragging() or hitAddon(i.Position) then return end
			if i.UserInputType~=Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.Touch then return end
			local startPos=i.Position
			local swiped,cancelled=false,false
			ctx.startDrag(i,function(pos)
				if cancelled then return end
				local dx,dy=pos.X-startPos.X,pos.Y-startPos.Y
				if not swiped then
					if math.abs(dy)>10 and math.abs(dy)>math.abs(dx) then
						cancelled=true
						ctx.stopDrag()
						return
					end
					if math.abs(dx)>6 and math.abs(dx)>=math.abs(dy) then
						swiped=true
						ctx.lockScrolls(row)
					end
				end
				if swiped then
					if dx>8 and not state then
						set(true,true)
					elseif dx<-8 and state then
						set(false,true)
					end
				end
			end,function()
				if not swiped and not cancelled then
					set(not state,true)
				end
			end)
		end)

		if opts.Flag~=false then
			ctx.cfgReg[key]={get=function() return state end,set=function(v) set(v,true) end}
		end
		ctx.regSearch(parent,text,wrap)
		if opts.Bindable then
			ctx.regBind(key,text,"toggle",function() set(not state,true) end,{getState=function() return state end})
		end

		local api=ctx.attachElements(subBody)
		api.Set=function(_,v,fire) set(v,fire~=false) end
		api.Get=function() return state end
		api.SubBody=subBody

		local addonOrd=0

		function api:AddInlineColor(defCol,onColor,o)
			o=o or {}
			addonOrd+=1
			local col=defCol or Color3.fromRGB(215,92,92)
			local flag=ctx.rawKey(o.Flag~=nil and o.Flag or (key.."_Color"))

			local swBtn=ctx.mk("TextButton",addonWrap,{
				LayoutOrder=addonOrd,
				Size=UDim2.fromOffset(18,18),
				BackgroundTransparency=1,
				Text="",
				AutoButtonColor=false,
				ZIndex=z+3
			})
			local swIcon=ctx.mk("ImageLabel",swBtn,{
				AnchorPoint=Vector2.new(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.fromOffset(14,14),
				BackgroundTransparency=1,
				Image=K.PALETTE or "rbxassetid://10734910430",
				ImageColor3=col,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=z+4
			})
			swBtn.MouseEnter:Connect(function() ctx.tw(swIcon,.14,{Size=UDim2.fromOffset(16,16)},Enum.EasingStyle.Quad) end)
			swBtn.MouseLeave:Connect(function() ctx.tw(swIcon,.14,{Size=UDim2.fromOffset(14,14)},Enum.EasingStyle.Quad) end)

			local function setCol(c,fire)
				col=c
				swIcon.ImageColor3=col
				if fire and onColor then onColor(col) end
			end

			swBtn.Activated:Connect(function()
				ctx.openColorPopup(o.Title or text,col,function(c) setCol(c,true) end,true)
			end)

			if o.Flag~=false then
				ctx.cfgReg[flag]={
					get=function() return {c={col.R,col.G,col.B}} end,
					set=function(t) if type(t)=="table" and t.c then setCol(Color3.new(t.c[1],t.c[2],t.c[3]),true) end end
				}
			end

			task.defer(syncTitleW)
			return {
				Set=function(_,c,fire) setCol(c,fire~=false) end,
				Get=function() return col end
			}
		end

		function api:AddInlineDropdown(listSrc,defOpt,multi,onPick,o)
			o=o or {}
			addonOrd+=1
			local flag=ctx.rawKey(o.Flag~=nil and o.Flag or (key.."_Options"))
			local curSrc=listSrc
			local function getOpts() return type(curSrc)=="function" and curSrc() or curSrc end

			local sel=not multi and (defOpt and ctx.rawKey(defOpt) or (type(curSrc)=="table" and curSrc[1] and ctx.rawKey(curSrc[1])) or "None") or nil
			local chosen={}
			if multi and type(defOpt)=="table" then
				for _,v in ipairs(defOpt) do chosen[ctx.rawKey(v)]=true end
			end

			local function getSelected()
				if not multi then return sel end
				local out={}
				for _,it in ipairs(getOpts()) do
					local k=ctx.rawKey(it)
					if chosen[k] then table.insert(out,k) end
				end
				return out
			end

			local btn=ctx.mk("TextButton",addonWrap,{
				LayoutOrder=addonOrd,
				Size=UDim2.fromOffset(18,18),
				BackgroundTransparency=1,
				Text="",
				AutoButtonColor=false,
				ZIndex=z+3
			})
			local bars={}
			for b=1,3 do
				bars[b]=ctx.mk("Frame",btn,{
					AnchorPoint=Vector2.new(.5,0),
					Position=UDim2.new(.5,0,0,4+(b-1)*4),
					Size=UDim2.fromOffset(10,1.5),
					BackgroundColor3=C.SUB,
					BorderSizePixel=0,
					ZIndex=z+4
				})
				ctx.round(bars[b],1)
			end
			btn.MouseEnter:Connect(function()
				for _,bar in ipairs(bars) do ctx.tw(bar,.14,{BackgroundColor3=C.TXT},Enum.EasingStyle.Quad) end
			end)
			btn.MouseLeave:Connect(function()
				for _,bar in ipairs(bars) do ctx.tw(bar,.14,{BackgroundColor3=C.SUB},Enum.EasingStyle.Quad) end
			end)

			local function setVal(v,fire)
				if multi then
					table.clear(chosen)
					if type(v)=="table" then
						for _,x in ipairs(v) do chosen[ctx.rawKey(x)]=true end
					end
					if fire and onPick then onPick(getSelected()) end
				else
					sel=v and ctx.rawKey(v) or "None"
					if fire and onPick then onPick(sel) end
				end
			end

			btn.Activated:Connect(function()
				ctx.openDropPopup(o.Title or text,getOpts,multi,chosen,sel,function(res)
					if not multi then sel=res end
					if onPick then onPick(res) end
				end,true)
			end)

			if o.Flag~=false then
				ctx.cfgReg[flag]={get=getSelected,set=function(v) setVal(v,true) end}
			end

			task.defer(syncTitleW)
			return {
				Set=function(_,v,fire) setVal(v,fire~=false) end,
				Get=getSelected,
				Refresh=function(_,newSrc) curSrc=newSrc end
			}
		end

		function api:AddInlineInput(placeholder,defVal,onSave,o)
			o=o or {}
			addonOrd+=1
			local flag=ctx.rawKey(o.Flag~=nil and o.Flag or (key.."_Input"))
			local curVal=tostring(defVal or "")

			local btn=ctx.mk("TextButton",addonWrap,{
				LayoutOrder=addonOrd,
				Size=UDim2.fromOffset(18,18),
				BackgroundTransparency=1,
				Text="",
				AutoButtonColor=false,
				ZIndex=z+3
			})
			local icon=ctx.mk("ImageLabel",btn,{
				AnchorPoint=Vector2.new(.5,.5),
				Position=UDim2.fromScale(.5,.5),
				Size=UDim2.fromOffset(11,11),
				BackgroundTransparency=1,
				Image=K.PENCIL,
				ImageColor3=C.SUB,
				ScaleType=Enum.ScaleType.Fit,
				ZIndex=z+4
			})
			btn.MouseEnter:Connect(function() ctx.tw(icon,.14,{ImageColor3=C.TXT},Enum.EasingStyle.Quad) end)
			btn.MouseLeave:Connect(function() ctx.tw(icon,.14,{ImageColor3=C.SUB},Enum.EasingStyle.Quad) end)

			local function setVal(v,fire)
				curVal=tostring(v or "")
				if fire and onSave then onSave(curVal) end
			end

			btn.Activated:Connect(function()
				ctx.openInputPopup(o.Title or text,placeholder,curVal,function(v) setVal(v,true) end,true)
			end)

			if o.Flag~=false then
				ctx.cfgReg[flag]={get=function() return curVal end,set=function(v) setVal(v,true) end}
			end

			task.defer(syncTitleW)
			return {
				Set=function(_,v,fire) setVal(v,fire~=false) end,
				Get=function() return curVal end
			}
		end

		return api
	end
end
