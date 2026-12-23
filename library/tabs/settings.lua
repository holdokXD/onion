return function(ctx)
	function ctx.buildSettingsTab(s)
		if ctx.settingsBuilt then return end
		ctx.settingsBuilt=true
		s=type(s)=="table" and s or {}

		local tabName=s.Name or "Settings"
		local tabIcon=s.Icon or (type(tabName)=="table" and (tabName.icon or tabName[3])) or "settings"
		local settingsPage=ctx.createTab(tabName,true,tabIcon)
		ctx.settingsTabKey=ctx.rawKey(tabName)
		local sLeft,sRight,sSec=ctx.createColumns(settingsPage)
		local tr=ctx.tr

		if s.Language then
			ctx.lang=s.Language
		end

		local defNotify=s.NotifyPosition or ctx.notifyPos or "Center"
		ctx.notifyPos=defNotify
		ctx.notifyList.HorizontalAlignment=ctx.notifyAligns[defNotify] or Enum.HorizontalAlignment.Center

		local defTopBar=type(s.TopBarItems)=="table" and s.TopBarItems or {"Game","Time","FPS","MS"}
		local function applyTopBar(list)
			local on={}
			for _,k in ipairs(list) do on[k]=true end
			for k,v in pairs(ctx.topItems) do v.wrap.Visible=on[k]==true end
		end
		applyTopBar(defTopBar)

		local defBinds=s.EnableBinds==true
		ctx.bindsCfg.enabled=defBinds
		ctx.refreshAllBinds()

		local secInterface=ctx.attachElements(sSec(sLeft,"Interface"))
		secInterface:AddDropdown("Language",{"English","Русский"},ctx.lang,false,function(v)
			ctx.lang=v
			ctx.refreshLang()
		end)
		secInterface:AddDropdown("Notify Position",{"Bottom Left","Bottom Right","Center"},defNotify,false,function(v)
			ctx.notifyPos=v
			ctx.notifyList.HorizontalAlignment=ctx.notifyAligns[v] or Enum.HorizontalAlignment.Center
			ctx.notify(tr("Notify: ")..tr(v),2)
		end)
		secInterface:AddDropdown("Top Bar Items",{"Game","Time","FPS","MS"},defTopBar,true,applyTopBar)

		local secBinds=ctx.attachElements(sSec(sLeft,"Binds"))
		local enableBindsTgl=secBinds:AddToggle("Enable Binds",defBinds,function(v)
			ctx.bindsCfg.enabled=v
			ctx.refreshAllBinds()
		end,{Flag="Enable Binds"})
		ctx.setEnableBinds=function(v,fire) enableBindsTgl:Set(v,fire) end
		enableBindsTgl:AddButton("Open",function()
			ctx.openBindsPopup()
		end)

		local secCfg=ctx.attachElements(sSec(sRight,"Configs"))
		local cfgInput=secCfg:AddInput("Config name")
		local cfgDrop=secCfg:AddDropdown("Configs",ctx.configs.list,"None",false,function(v)
			if v and v~="None" then cfgInput:Set(v) end
		end,{Flag=false})

		local function targetCfg()
			return ctx.configs.clean(cfgInput:Get()~="" and cfgInput:Get() or cfgDrop:Get())
		end

		local autoToggle
		autoToggle=secCfg:AddToggle("Auto Load",false,function(v)
			local ok=ctx.configs.setAuto(targetCfg(),v)
			if not ok and v then
				autoToggle:Set(false,false)
			end
		end,{Flag=false})

		ctx.onAutoConfigDetected=function(n)
			cfgInput:Set(n)
			cfgDrop:Set(n,false)
			autoToggle:Set(true,false)
		end

		ctx.onConfigDirChanged=function()
			local autoName=ctx.configs.getAutoName()
			if autoName then
				cfgInput:Set(autoName)
				cfgDrop:Set(autoName,false)
				autoToggle:Set(true,false)
			else
				cfgInput:Set("")
				cfgDrop:Set("None",false)
				autoToggle:Set(false,false)
			end
		end

		secCfg:AddButton("Save Config",function()
			local ok,n=ctx.configs.save(targetCfg(),autoToggle:Get())
			if ok then cfgDrop:Set(n,false) end
		end)

		secCfg:AddButton("Load Config",function()
			ctx.configs.load(targetCfg(),autoToggle:Get())
		end)

		secCfg:AddButton("Delete Config",function()
			local ok,n,clearedAuto=ctx.configs.delete(targetCfg())
			if ok then
				if clearedAuto then autoToggle:Set(false,false) end
				if cfgDrop:Get()==n then cfgDrop:Set("None",false) end
				cfgInput:Set("")
			end
		end)

		ctx.refreshLang()
	end
end
