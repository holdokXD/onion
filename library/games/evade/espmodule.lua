return function()
	return function(tab,opts)
		opts=opts or {}
		local sec=tab:AddSection(opts.Side or "Full",opts.Title or {"ESP","ESP"},opts.ElementOpts)
		local host=sec
		local masterTgl=nil

		if opts.MasterToggle~=false then
			masterTgl=sec:AddToggle(opts.MasterToggle or {"Enable ESP","Включить ESP"},opts.MasterDefault==true,opts.OnMasterToggle,{
				Bindable=opts.MasterBindable~=false,
				Flag=opts.MasterFlag
			})
			host=masterTgl
		end

		local api={
			Section=sec,
			Master=masterTgl
		}

		function api:AddTarget(label,o)
			o=o or {}
			local targetHost=o.OutsideMaster and sec or host
			local tgl=targetHost:AddToggle(label,o.Default==true,o.OnToggle,{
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

		function api:AddSubtitle(t) return host:AddSubtitle(t) end
		function api:AddLabel(t) return host:AddLabel(t) end
		function api:AddButton(t,cb,o) return host:AddButton(t,cb,o) end
		function api:AddInput(p,cb,o) return host:AddInput(p,cb,o) end
		function api:AddToggle(t,d,cb,o) return host:AddToggle(t,d,cb,o) end
		function api:AddSlider(t,mn,mx,d,cb,o) return host:AddSlider(t,mn,mx,d,cb,o) end
		function api:AddDropdown(t,l,d,m,cb,o) return host:AddDropdown(t,l,d,m,cb,o) end
		function api:AddColorpicker(t,d,cb,o) return host:AddColorpicker(t,d,cb,o) end

		return api
	end
end
