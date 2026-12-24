local BASE="https://raw.githubusercontent.com/holdokXD/onion/refs/heads/main/library/"

local FILES={
	"core/utils.lua",
	"core/notify.lua",
	"core/binds.lua",
	"core/window.lua",
	"elements/subtitle.lua",
	"elements/label.lua",
	"elements/button.lua",
	"elements/input.lua",
	"elements/toggle.lua",
	"elements/slider.lua",
	"elements/dropdown.lua",
	"elements/colorpicker.lua",
	"core/configs.lua",
	"tabs/info.lua",
	"tabs/settings.lua",
	"core/api.lua"
}

local reqFn=type(request)=="function" and request or (type(http_request)=="function" and http_request) or (syn and syn.request)
local bust="?v="..tostring(os.time())

local function fetchFile(url)
	local ok,res=pcall(function() return game:HttpGet(url) end)
	if ok and type(res)=="string" and #res>0 and not res:match("^404:") then
		return res
	end
	if reqFn then
		local ok2,r=pcall(reqFn,{Url=url,Method="GET"})
		if ok2 and type(r)=="table" and r.StatusCode==200 and type(r.Body)=="string" and #r.Body>0 then
			return r.Body
		end
		return nil,ok2 and ("HTTP "..tostring(r and r.StatusCode)) or tostring(r)
	end
	return nil,tostring(res)
end

local mods={}
local left=#FILES
local done=Instance.new("BindableEvent")

for idx,path in ipairs(FILES) do
	task.spawn(function()
		task.wait((idx-1)*.03)
		local url=BASE..path..bust
		local src,err=fetchFile(url)
		if not src then
			task.wait(.25)
			src,err=fetchFile(url)
		end
		if src then
			local fn,synErr=loadstring(src,path)
			if fn then
				local ok2,mod=pcall(fn)
				if ok2 and type(mod)=="function" then
					mods[path]=mod
				else
					warn("[Onion] init error in "..path..": "..tostring(mod))
				end
			else
				warn("[Onion] syntax error in "..path..": "..tostring(synErr))
			end
		else
			warn("[Onion] failed to fetch "..path.." ("..tostring(err)..")")
		end
		left-=1
		if left==0 then done:Fire() end
	end)
end

if left>0 then done.Event:Wait() end
done:Destroy()

local function mergeOpts(base,extra)
	if not base then return extra end
	local out={}
	for k,v in pairs(base) do out[k]=v end
	if type(extra)=="table" then
		for k,v in pairs(extra) do out[k]=v end
	end
	return out
end

local Onion={}
local activeCtx=nil

function Onion:Notify(msg,dur)
	if activeCtx and activeCtx.notify then
		activeCtx.notify(msg,dur)
	end
end

function Onion:CreateWindow(opts)
	local ctx={opts=opts or {},el={}}
	for _,path in ipairs(FILES) do
		if mods[path] then
			mods[path](ctx)
		end
	end

	ctx.attachElements=function(parent,defOpts)
		local api={}
		function api:AddSubtitle(text) return ctx.el.Subtitle(parent,text) end
		function api:AddLabel(text) return ctx.el.Label(parent,text) end
		function api:AddButton(text,cb,o) return ctx.el.Button(parent,text,cb,mergeOpts(defOpts,o)) end
		function api:AddInput(placeholder,cb,o) return ctx.el.Input(parent,placeholder,cb,mergeOpts(defOpts,o)) end
		function api:AddToggle(text,def,cb,o) return ctx.el.Toggle(parent,text,def,cb,mergeOpts(defOpts,o)) end
		function api:AddSlider(text,min,max,def,cb,o) return ctx.el.Slider(parent,text,min,max,def,cb,mergeOpts(defOpts,o)) end
		function api:AddDropdown(text,list,def,multi,cb,o) return ctx.el.Dropdown(parent,text,list,def,multi,cb,mergeOpts(defOpts,o)) end
		function api:AddColorpicker(text,def,cb,o) return ctx.el.Colorpicker(parent,text,def,cb,mergeOpts(defOpts,o)) end
		return api
	end

	if ctx.opts.InfoTab~=false and ctx.buildInfoTab then
		ctx.buildInfoTab(ctx.opts.Info)
	end
	if ctx.opts.SettingsTab~=false and ctx.buildSettingsTab then
		ctx.buildSettingsTab(ctx.opts.Settings)
	end
	if ctx.startApi then
		ctx.startApi()
	end

	activeCtx=ctx

	local Win={}
	local firstUserTab=nil
	local finalized=false
	local readyToShow=false
	local welcomeHeld=ctx.opts.HoldInit==true

	local function finishInit()
		readyToShow=true
		if finalized or welcomeHeld or ctx.closing or not ctx.onion.Parent then return end
		finalized=true
		if not ctx.topBarApplied and ctx.applyTopBar then
			ctx.applyTopBar({"Time","FPS","MS"})
		end
		if not ctx.activeTab then
			local defTab=ctx.opts.DefaultTab
			if defTab~=nil then
				if type(defTab)=="number" then
					ctx.selectTabByIndex(defTab)
				else
					ctx.selectTab(defTab)
				end
			else
				local target=firstUserTab or (ctx.infoTabKey and ctx.tabs[ctx.infoTabKey] and ctx.infoTabKey) or (ctx.settingsTabKey and ctx.tabs[ctx.settingsTabKey] and ctx.settingsTabKey)
				if target then
					ctx.selectTab(target)
				else
					ctx.showEmptyPage()
				end
			end
		end
		local pickedBeforeAuto=ctx.langPicked and ctx.lang or nil
		if ctx.configs and ctx.configs.runAuto then
			ctx.configs.runAuto()
		end
		if pickedBeforeAuto and ctx.setLang then
			ctx.setLang(pickedBeforeAuto,true)
		end
		if ctx.topBar and ctx.topBar.Parent then
			ctx.topBar.Visible=true
		end
		ctx.setMenuVisible(true)
	end

	ctx.holdWelcome=function()
		welcomeHeld=true
		if ctx.topBar and ctx.topBar.Parent then ctx.topBar.Visible=false end
		if ctx.mainCanvas and ctx.mainCanvas.Parent then ctx.mainCanvas.Visible=false end
		if ctx.menuBackdrop and ctx.menuBackdrop.Parent then ctx.menuBackdrop.Visible=false end
		ctx.menuOpen=false
		finalized=false
	end

	ctx.releaseWelcome=function()
		welcomeHeld=false
		if readyToShow then
			finishInit()
		end
	end

	function Win:LoadModule(path)
		local p=tostring(path or ""):gsub("^/+","")
		if not p:match("%.lua$") then p=p..".lua" end
		local mod=mods[p]
		if not mod then
			local url=BASE..p..bust
			local src,err=fetchFile(url)
			if not src then
				task.wait(.25)
				src,err=fetchFile(url)
			end
			if src then
				local fn,synErr=loadstring(src,p)
				if fn then
					local ok2,res=pcall(fn)
					if ok2 and type(res)=="function" then
						mod=res
						mods[p]=mod
					else
						warn("[Onion] init error in "..p..": "..tostring(res))
					end
				else
					warn("[Onion] syntax error in "..p..": "..tostring(synErr))
				end
			else
				warn("[Onion] failed to fetch "..p.." ("..tostring(err)..")")
			end
		end
		if mod then return mod(ctx) end
		return nil
	end

	function Win:AddTab(name,icon)
		local page=ctx.createTab(name,false,icon)
		local leftCol,rightCol,addSec,fullCol=ctx.createColumns(page)
		local k=ctx.rawKey(name)
		if not firstUserTab then firstUserTab=k end
		local tabApi={}
		function tabApi:AddSection(side,title,defOpts)
			local s=type(side)=="string" and side:lower() or side
			local col=(s=="full" or s=="wide" or s==0) and fullCol or ((s=="right" or s==2) and rightCol or leftCol)
			local body=addSec(col,title)
			return ctx.attachElements(body,defOpts)
		end
		return tabApi
	end

	function Win:AddInfoTab(iOpts)
		if ctx.buildInfoTab then
			ctx.buildInfoTab(iOpts)
		end
	end

	function Win:AddSettingsTab(sOpts)
		if ctx.buildSettingsTab then
			ctx.buildSettingsTab(sOpts)
		end
		if not finalized then
			task.defer(finishInit)
		end
	end

	function Win:SelectTab(val)
		if type(val)=="number" then
			ctx.selectTabByIndex(val)
		else
			ctx.selectTab(val)
		end
	end

	function Win:Notify(msg,dur)
		ctx.notify(msg,dur)
	end

	function Win:Toggle(show)
		ctx.setMenuVisible(show==nil and not ctx.menuOpen or show)
	end

	function Win:Unload()
		ctx.unloadMenu()
	end

	function Win:SetConfigFolder(path)
		ctx.configs.setDir(path)
	end

	function Win:SaveConfig(name)
		return ctx.configs.save(name)
	end

	function Win:LoadConfig(name)
		return ctx.configs.load(name)
	end

	function Win:DeleteConfig(name)
		return ctx.configs.delete(name)
	end

	if ctx.opts.SettingsTab~=false then
		task.defer(finishInit)
	else
		task.delay(2,finishInit)
	end

	return Win
end

return Onion
