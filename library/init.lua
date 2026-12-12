local BASE="https://raw.githubusercontent.com/holdokXD/onion/main/library/"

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

local mods={}
local left=#FILES
local done=Instance.new("BindableEvent")

for _,path in ipairs(FILES) do
	task.spawn(function()
		local ok,src=pcall(function() return game:HttpGet(BASE..path) end)
		if ok and type(src)=="string" and #src>0 then
			local fn,err=loadstring(src,path)
			if fn then
				local ok2,mod=pcall(fn)
				if ok2 and type(mod)=="function" then
					mods[path]=mod
				else
					warn("[Onion] init error in "..path..": "..tostring(mod))
				end
			else
				warn("[Onion] syntax error in "..path..": "..tostring(err))
			end
		else
			warn("[Onion] failed to fetch "..path)
		end
		left-=1
		if left==0 then done:Fire() end
	end)
end

if left>0 then done.Event:Wait() end
done:Destroy()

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

	ctx.attachElements=function(parent)
		local api={}
		function api:AddSubtitle(text) return ctx.el.Subtitle(parent,text) end
		function api:AddLabel(text) return ctx.el.Label(parent,text) end
		function api:AddButton(text,cb,o) return ctx.el.Button(parent,text,cb,o) end
		function api:AddInput(placeholder,cb) return ctx.el.Input(parent,placeholder,cb) end
		function api:AddToggle(text,def,cb,o) return ctx.el.Toggle(parent,text,def,cb,o) end
		function api:AddSlider(text,min,max,def,cb,o) return ctx.el.Slider(parent,text,min,max,def,cb,o) end
		function api:AddDropdown(text,list,def,multi,cb,o) return ctx.el.Dropdown(parent,text,list,def,multi,cb,o) end
		function api:AddColorpicker(text,def,cb,o) return ctx.el.Colorpicker(parent,text,def,cb,o) end
		return api
	end

	if ctx.opts.InfoTab~=false and ctx.buildInfoTab then
		ctx.buildInfoTab()
	end
	if ctx.opts.SettingsTab~=false and ctx.buildSettingsTab then
		ctx.buildSettingsTab()
	end
	if ctx.startApi then
		ctx.startApi()
	end

	activeCtx=ctx

	local Win={}
	local firstUserTab=nil

	function Win:AddTab(name)
		local page=ctx.createTab(name,false)
		local leftCol,rightCol,addSec=ctx.createColumns(page)
		local k=ctx.rawKey(name)
		if not firstUserTab then firstUserTab=k end
		local tabApi={}
		function tabApi:AddSection(side,title)
			local col=(side=="Right" or side=="right" or side==2) and rightCol or leftCol
			local body=addSec(col,title)
			return ctx.attachElements(body)
		end
		return tabApi
	end

	function Win:SelectTab(name)
		ctx.selectTab(ctx.rawKey(name))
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

	task.defer(function()
		if not ctx.activeTab then
			local target=firstUserTab or (ctx.tabs["Info"] and "Info") or (ctx.tabs["Settings"] and "Settings")
			if target then ctx.selectTab(target) end
		end
		if ctx.configs and ctx.configs.runAuto then
			ctx.configs.runAuto()
		end
		ctx.setMenuVisible(true)
	end)

	return Win
end

return Onion
