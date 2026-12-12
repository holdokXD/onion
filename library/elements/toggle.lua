return function(ctx)
	ctx.el.Toggle=function(parent,text,def,cb,opts)
		opts=opts or {}
		local key=ctx.rawKey(opts.Flag~=nil and opts.Flag or text)
		local state=def==true
		local K,C=ctx.K,ctx.C

		local wrap=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,K.EL_H),
			BackgroundTransparency=1,
			ZIndex=7
		})

		local row=ctx.mk("TextButton",wrap,{
			Size=UDim2.new(1,0,0,K.EL_H),
			BackgroundColor3=C.BG,
			BorderSizePixel=0,
			Text="",
			AutoButtonColor=false,
			ZIndex=7
		})
		ctx.round(row,10)
		ctx.strokeOf(row)
		local tl=ctx.lbl(row,ctx.tr(text),UDim2.new(1,-56,1,0),UDim2.fromOffset(10,0),C.TXT,12,Enum.Font.GothamMedium,nil,8)
		ctx.bindText(tl,text)

		local track=ctx.mk("Frame",row,{
			AnchorPoint=Vector2.new(1,.5),
			Position=UDim2.new(1,-10,.5,0),
			Size=UDim2.fromOffset(36,20),
			BackgroundColor3=state and C.ON or C.OFF,
			BorderSizePixel=0,
			ZIndex=8
		})
		ctx.round(track,10)

		local knob=ctx.mk("Frame",track,{
			AnchorPoint=Vector2.new(0,.5),
			Position=state and UDim2.new(0,18,.5,0) or UDim2.new(0,2,.5,0),
			Size=UDim2.fromOffset(16,16),
			BackgroundColor3=C.KNOB,
			BorderSizePixel=0,
			ZIndex=9
		})
		ctx.round(knob,8)

		local subWrap=ctx.mk("Frame",wrap,{
			Position=UDim2.fromOffset(-2,K.EL_H),
			Size=UDim2.new(1,4,0,0),
			BackgroundTransparency=1,
			ClipsDescendants=true,
			Visible=false,
			ZIndex=7
		})

		local subBody=ctx.mk("Frame",subWrap,{
			Position=UDim2.fromOffset(2,0),
			Size=UDim2.new(1,-4,0,0),
			AutomaticSize=Enum.AutomaticSize.Y,
			BackgroundTransparency=1,
			ZIndex=7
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
			local targetWrapH=openSub and (K.EL_H+subList.AbsoluteContentSize.Y+K.EL_PAD) or K.EL_H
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
			if ctx.isDragging() then return end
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
		return api
	end
end
