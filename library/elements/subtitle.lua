return function(ctx)
	ctx.el.Subtitle=function(parent,text)
		local row=ctx.mk("Frame",parent,{
			Size=UDim2.new(1,0,0,16),
			BackgroundTransparency=1,
			ZIndex=7
		})
		local t=ctx.lbl(row,ctx.tr(text),UDim2.new(1,-6,1,0),UDim2.fromOffset(3,0),ctx.C.DIM,10,Enum.Font.GothamSemibold,nil,8)
		ctx.bindText(t,text)
		local m=ctx.secMeta[parent]
		if m and not m.noSearch then
			row.LayoutOrder=#ctx.searchReg+1
		end
		return row
	end
end
