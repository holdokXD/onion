return function(ctx)
	local K,HS=ctx.K,ctx.S.HS
	local tr=ctx.tr

	local function list()
		if not ctx.hasFS then return {} end
		if not isfolder(K.CFG_DIR) then makefolder(K.CFG_DIR) end
		local out={}
		for _,f in ipairs(listfiles(K.CFG_DIR)) do
			local n=f:match("([^/\\]+)%.json$")
			if n then table.insert(out,n) end
		end
		table.sort(out)
		return out
	end

	local function clean(name)
		local n=tostring(name or ""):gsub("[^%w_%-]","")
		return n~="None" and n or ""
	end

	local function loadCfg(name,autoOn)
		if not ctx.hasFS then ctx.notify("FS not supported",2) return false end
		local n=clean(name)
		local p=K.CFG_DIR.."/"..n..".json"
		if n=="" or not isfile(p) then ctx.notify("Config not found",2) return false end
		local ok,data=pcall(HS.JSONDecode,HS,readfile(p))
		if not ok or type(data)~="table" then ctx.notify("Invalid config",2) return false end
		ctx.loadingCfg=true
		for k,v in pairs(data) do
			if ctx.cfgReg[k] then pcall(ctx.cfgReg[k].set,v) end
		end
		ctx.loadingCfg=false
		if autoOn then writefile(K.AUTO_FILE,n) end
		ctx.notify(tr("Config loaded: ")..n,2)
		return true
	end

	local function saveCfg(name,autoOn)
		if not ctx.hasFS then ctx.notify("FS not supported",2) return false end
		local n=clean(name)
		if n=="" then ctx.notify("Enter config name",2) return false end
		if not isfolder(K.CFG_DIR) then makefolder(K.CFG_DIR) end
		local data={}
		for k,v in pairs(ctx.cfgReg) do data[k]=v.get() end
		writefile(K.CFG_DIR.."/"..n..".json",HS:JSONEncode(data))
		if autoOn then writefile(K.AUTO_FILE,n) end
		ctx.notify(tr("Saved: ")..n,2)
		return true,n
	end

	local function deleteCfg(name)
		if not ctx.hasFS or type(delfile)~="function" then ctx.notify("FS not supported",2) return false end
		local n=clean(name)
		local p=K.CFG_DIR.."/"..n..".json"
		if n=="" or not isfile(p) then ctx.notify("Config not found",2) return false end
		delfile(p)
		local clearedAuto=false
		if isfile(K.AUTO_FILE) and readfile(K.AUTO_FILE)==n then
			delfile(K.AUTO_FILE)
			clearedAuto=true
		end
		ctx.notify(tr("Deleted: ")..n,2)
		return true,n,clearedAuto
	end

	local function setAuto(name,enabled)
		if not ctx.hasFS then
			ctx.notify("FS not supported",2)
			return false
		end
		if not isfolder(K.CFG_DIR) then makefolder(K.CFG_DIR) end
		if enabled then
			local n=clean(name)
			if n=="" or not isfile(K.CFG_DIR.."/"..n..".json") then
				ctx.notify("Select a config",2)
				return false
			end
			writefile(K.AUTO_FILE,n)
			ctx.notify(tr("Auto-load: ")..n,2)
			return true
		else
			if isfile(K.AUTO_FILE) then
				if type(delfile)=="function" then delfile(K.AUTO_FILE) else writefile(K.AUTO_FILE,"") end
			end
			ctx.notify("Auto-load disabled",2)
			return true
		end
	end

	local function getAutoName()
		if not (ctx.hasFS and isfile(K.AUTO_FILE)) then return nil end
		local n=readfile(K.AUTO_FILE):gsub("%s+","")
		if n~="" and isfile(K.CFG_DIR.."/"..n..".json") then return n end
		return nil
	end

	local function runAuto()
		local n=getAutoName()
		if n then
			if ctx.onAutoConfigDetected then ctx.onAutoConfigDetected(n) end
			loadCfg(n,false)
		end
	end

	ctx.configs={
		list=list,
		clean=clean,
		load=loadCfg,
		save=saveCfg,
		delete=deleteCfg,
		setAuto=setAuto,
		getAutoName=getAutoName,
		runAuto=runAuto
	}
end
