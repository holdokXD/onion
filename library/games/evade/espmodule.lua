return function()
	return function(tab,opts)
		opts=opts or {}
		local elOpts=opts.ElementOpts
		local leftSec=tab:AddSection("Left",opts.LeftTitle or {"ESP","ESP"},elOpts)
		local rightSec=tab:AddSection("Right",opts.RightTitle or {"ESP Settings","Настройки ESP"},elOpts)

		local masterTgl=nil
		if opts.MasterToggle then
			masterTgl=leftSec:AddToggle(opts.MasterToggle,opts.MasterDefault==true,opts.OnMasterToggle,{
				Bindable=opts.MasterBindable~=false,
				Flag=opts.MasterFlag
			})
		end

		local api={
			Left=leftSec,
			Right=rightSec,
			Master=masterTgl
		}

		function api:AddTarget(label,o)
			o=o or {}
			local host=(o.InsideMaster and masterTgl) or leftSec
			local tgl=host:AddToggle(label,o.Default==true,o.OnToggle,{
				Bindable=o.Bindable==true,
				Flag=o.Flag,
				Height=o.Height,
				TextSize=o.TextSize
			})
			local colApi=o.Color and tgl:AddInlineColor(o.Color,o.OnColor,{Title=o.ColorTitle}) or nil
			local optApi=o.Options and tgl:AddInlineDropdown(o.Options,o.DefaultOptions,o.Multi~=false,o.OnOptions,{Title=o.OptionsTitle}) or nil
			local inpApi=o.Input and tgl:AddInlineInput(o.InputPlaceholder,o.InputDefault,o.OnInput,{Title=o.InputTitle}) or nil
			return tgl,colApi,optApi,inpApi
		end

		function api:AddSubtitle(t) return rightSec:AddSubtitle(t) end
		function api:AddLabel(t) return rightSec:AddLabel(t) end
		function api:AddButton(t,cb,o) return rightSec:AddButton(t,cb,o) end
		function api:AddInput(p,cb,o) return rightSec:AddInput(p,cb,o) end
		function api:AddToggle(t,d,cb,o) return rightSec:AddToggle(t,d,cb,o) end
		function api:AddSlider(t,mn,mx,d,cb,o) return rightSec:AddSlider(t,mn,mx,d,cb,o) end
		function api:AddDropdown(t,l,d,m,cb,o) return rightSec:AddDropdown(t,l,d,m,cb,o) end
		function api:AddColorpicker(t,d,cb,o) return rightSec:AddColorpicker(t,d,cb,o) end

		return api
	end
end
