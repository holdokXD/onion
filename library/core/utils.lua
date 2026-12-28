return function(ctx)
	local S={
		CG=game:GetService("CoreGui"),
		TS=game:GetService("TweenService"),
		UIS=game:GetService("UserInputService"),
		RS=game:GetService("RunService"),
		Players=game:GetService("Players"),
		Market=game:GetService("MarketplaceService"),
		HS=game:GetService("HttpService"),
		TxtS=game:GetService("TextService"),
		TPS=game:GetService("TeleportService")
	}
	ctx.S=S

	local player=S.Players.LocalPlayer
	ctx.player=player
	ctx.started=os.clock()
	ctx.sessionId=S.HS:GenerateGUID(false)

	local old=S.CG:FindFirstChild("onion")
	if old then old:Destroy() end

	local onion=Instance.new("Folder",S.CG)
	onion.Name="onion"
	ctx.onion=onion

	ctx.conns,ctx.popupConns,ctx.popupTweens={},{},{}
	ctx.cfgReg,ctx.searchReg,ctx.secMeta,ctx.movedItems,ctx.i18n={},{},{},{},{}
	ctx.bindReg,ctx.bindState,ctx.bindBtns={},{},{}

	local o=ctx.opts
	local baseDir=(o.Folder or "onion_cfg"):gsub("\\","/"):gsub("/+$","")
	local cfgDir=(o.ConfigFolder or baseDir):gsub("\\","/"):gsub("/+$","")
	local K={
		TITLE=o.Title or "t.me/onion347",
		CFG_DIR=cfgDir,
		ASSET_DIR=baseDir.."/_assets",
		AUTO_FILE=cfgDir.."/_autoload.txt",
		API=o.ApiUrl~=nil and o.ApiUrl or "https://onionbot.onrender.com",
		API_KEY=o.ApiKey or "onion_secret_key",
		EL_H=34,
		EL_PAD=6,
		MIN_W=420,
		MIN_H=250,
		MAX_W=820,
		MAX_H=560,
		PAD=10,
		VER=o.Version or "v1.4",
		CREATORS=o.Creators or {t5vislt=true},
		SEARCH="rbxassetid://10734943674",
		PENCIL="rbxassetid://10734919691",
		EYE="rbxassetid://10723346959",
		EYE_OFF="rbxassetid://10723346871",
		SEND="rbxassetid://10734943902",
		YT="rbxassetid://10747384394",
		PALETTE="rbxassetid://10734910430"
	}
	ctx.K=K

	ctx.ICONS={
		home="rbxassetid://10723407389",
		info="rbxassetid://10723415903",
		eye="rbxassetid://10723346959",
		["eye-off"]="rbxassetid://10723346871",
		settings="rbxassetid://10734950309",
		user="rbxassetid://10747373176",
		shield="rbxassetid://10734951847",
		palette="rbxassetid://10734910430",
		search="rbxassetid://10734943674",
		pencil="rbxassetid://10734919691",
		send="rbxassetid://10734943902",
		youtube="rbxassetid://10747384394"
	}

	local ICON_ALIAS={
		main="home",
		visual="eye",
		esp="eye",
		config="settings",
		eye_off="eye-off"
	}

	ctx.isCreator=K.CREATORS[player.Name]==true
	ctx.hasFS=type(writefile)=="function" and type(readfile)=="function" and type(isfile)=="function" and type(listfiles)=="function" and type(isfolder)=="function" and type(makefolder)=="function"
	ctx.getAsset=type(getcustomasset)=="function" and getcustomasset or (type(getsynasset)=="function" and getsynasset)

	function ctx.ensureFolder(path)
		if not ctx.hasFS or type(path)~="string" or path=="" then return end
		local clean=path:gsub("\\","/"):gsub("/+$","")
		local cur=""
		for part in clean:gmatch("[^/]+") do
			cur=cur=="" and part or (cur.."/"..part)
			if not isfolder(cur) then
				pcall(makefolder,cur)
			end
		end
	end

	local C={
		BG=Color3.fromRGB(19,19,22),
		HOV=Color3.fromRGB(27,27,31),
		STROKE=Color3.fromRGB(36,36,41),
		TXT=Color3.fromRGB(224,224,230),
		SUB=Color3.fromRGB(132,132,140),
		DIM=Color3.fromRGB(98,98,106),
		ON=Color3.fromRGB(48,209,88),
		LINK=Color3.fromRGB(82,148,255),
		OFF=Color3.fromRGB(50,50,56),
		KNOB=Color3.fromRGB(238,238,242),
		TRACK=Color3.fromRGB(38,38,44),
		FILL=Color3.fromRGB(198,200,210)
	}
	ctx.C=C

	ctx.lang=o.Language or "English"
	ctx.RU={
		["Info"]="Инфо",
		["Binds"]="Бинды",
		["Settings"]="Настройки",
		["Interface"]="Интерфейс",
		["Configs"]="Конфиги",
		["Role"]="Статус",
		["Version"]="Версия",
		["Executor"]="Эксплоит",
		["Unknown"]="Неизвестно",
		["Changelog"]="Логи",
		["The best channel"]="Самый лучший канал",
		["Join"]="Перейти",
		["Copied"]="Скопировано",
		["Copied: "]="Скопировано: ",
		["Clipboard not supported"]="Буфер обмена не поддерживается",
		["News about the script and updates"]="Новости о скрипте и обновлениях",
		["YouTube channel with script showcases"]="YouTube канал с обзорами скриптов",
		["Language"]="Язык",
		["Notify Position"]="Позиция notify",
		["Top Bar Items"]="Элементы бара",
		["Enable Binds"]="Включить бинды",
		["Open"]="Открыть",
		["Size"]="Размер",
		["Opacity"]="Прозрачность",
		["Reset"]="Сбросить",
		["Rename"]="Переименовать",
		["Save"]="Сохранить",
		["Toggle Menu"]="Открыть меню",
		["Config name"]="Название кфг",
		["Auto Load"]="Автозагрузка",
		["Save Config"]="Сохранить кфг",
		["Load Config"]="Загрузить кфг",
		["Delete Config"]="Удалить кфг",
		["Search..."]="Поиск...",
		["None"]="Нет",
		["Bottom Left"]="Слева снизу",
		["Bottom Right"]="Справа снизу",
		["Center"]="По центру",
		["Nick"]="Ник",
		["Game"]="Игра",
		["Time"]="Время",
		["FPS"]="FPS",
		["Config loaded: "]="Кфг загружен: ",
		["Saved: "]="Сохранено: ",
		["Deleted: "]="Удалено: ",
		["Config not found"]="Кфг не найден",
		["Enter config name"]="Введите название кфг",
		["FS not supported"]="ФС не поддерживается",
		["Invalid config"]="Ошибка кфг",
		["Select a config"]="Выберите кфг",
		["Auto-load: "]="Автозагрузка: ",
		["Auto-load disabled"]="Автозагрузка выкл.",
		["Positions reset"]="Позиции сброшены",
		["Notify: "]="Notify: "
	}

	if type(o.RU)=="table" then
		for k,v in pairs(o.RU) do
			ctx.RU[k]=v
		end
	end

	function ctx.rawKey(v)
		if type(v)=="table" then
			return tostring(v.en or v[1] or "")
		end
		return tostring(v or "")
	end

	function ctx.tr(v)
		if type(v)=="table" then
			if ctx.lang=="Русский" then
				return tostring(v.ru or v[2] or v.en or v[1] or "")
			end
			return tostring(v.en or v[1] or "")
		end
		local s=tostring(v or "")
		if ctx.lang=="Русский" then return ctx.RU[s] or s end
		return s
	end

	function ctx.lowerU(s)
		local out={}
		for _,c in utf8.codes(tostring(s or "")) do
			if (c>=65 and c<=90) or (c>=1040 and c<=1071) then
				c+=32
			elseif c==1025 then
				c=1105
			end
			table.insert(out,utf8.char(c))
		end
		return table.concat(out)
	end

	function ctx.matchQuery(v,q)
		if q=="" then return true end
		if type(v)=="table" then
			local en=ctx.lowerU(v.en or v[1] or "")
			local ru=ctx.lowerU(v.ru or v[2] or "")
			return en:find(q,1,true)~=nil or ru:find(q,1,true)~=nil
		end
		local s=tostring(v or "")
		if ctx.lowerU(s):find(q,1,true) then return true end
		if ctx.RU[s] and ctx.lowerU(ctx.RU[s]):find(q,1,true) then return true end
		return false
	end

	function ctx.hexCol(h,fallback)
		if type(h)~="string" then return fallback or C.SUB end
		local s=h:gsub("#","")
		if #s==6 and s:match("^[0-9a-fA-F]+$") then
			return Color3.fromRGB(tonumber(s:sub(1,2),16),tonumber(s:sub(3,4),16),tonumber(s:sub(5,6),16))
		end
		return fallback or C.SUB
	end

	function ctx.bindText(obj,val,prop)
		prop=prop or "Text"
		obj[prop]=ctx.tr(val)
		table.insert(ctx.i18n,function()
			if obj.Parent then obj[prop]=ctx.tr(val) end
		end)
	end

	function ctx.getExec()
		if type(identifyexecutor)=="function" then
			local ok,n=pcall(identifyexecutor)
			if ok and type(n)=="string" and n~="" then return n end
		end
		if type(getexecutorname)=="function" then
			local ok,n=pcall(getexecutorname)
			if ok and type(n)=="string" and n~="" then return n end
		end
		return nil
	end

	function ctx.copyClip(str)
		local fn=type(setclipboard)=="function" and setclipboard or (type(toclipboard)=="function" and toclipboard)
		if fn then
			pcall(fn,str)
			return true
		end
		return false
	end

	function ctx.toRawUrl(u)
		if type(u)~="string" then return u end
		return u:gsub("^https?://github%.com/([^/]+/[^/]+)/blob/(.+)$","https://raw.githubusercontent.com/%1/%2")
	end

	function ctx.httpReq(opts)
		local req=type(request)=="function" and request or (type(http_request)=="function" and http_request) or (syn and syn.request)
		if not req then return nil end
		local ok,r=pcall(req,opts)
		if ok and type(r)=="table" then return r end
		return nil
	end

	function ctx.httpFetch(url)
		local ok,res=pcall(function() return game:HttpGet(url) end)
		if ok and type(res)=="string" and #res>32 and not res:match("^404:") then return res end
		local r=ctx.httpReq({Url=url,Method="GET"})
		if r and (not r.StatusCode or r.StatusCode==200) and type(r.Body)=="string" and #r.Body>32 then return r.Body end
		return nil
	end

	function ctx.loadCustomImg(imgObj,src,fileKey,onLoaded)
		if type(src)~="string" or src=="" then return end
		if src:match("^rbxassetid://") or src:match("^rbxasset://") then
			imgObj.Image=src
			if onLoaded then onLoaded() end
			return
		end
		if not (ctx.hasFS and ctx.getAsset and src:match("^https?://")) then return end
		task.spawn(function()
			ctx.ensureFolder(K.ASSET_DIR)
			local safe=(fileKey or "img"):gsub("[^%w_%-]","")
			local ext=src:match("%.(%a+)$") or "png"
			local path=K.ASSET_DIR.."/"..safe.."."..ext
			if not isfile(path) then
				local data=ctx.httpFetch(ctx.toRawUrl(src))
				if not data then return end
				pcall(writefile,path,data)
			end
			if isfile(path) and imgObj.Parent then
				local ok,asset=pcall(ctx.getAsset,path)
				if ok and type(asset)=="string" and asset~="" and imgObj.Parent then
					imgObj.Image=asset
					if onLoaded then onLoaded() end
				end
			end
		end)
	end

	local iconCache=(getgenv and getgenv()._onion_icon_cache_v2) or {}
	if getgenv then getgenv()._onion_icon_cache_v2=iconCache end

	local iconMap=iconCache.map
	local lucideMod=iconCache.lucide
	local iconsReady=(type(iconMap)=="table" and next(iconMap)~=nil) or lucideMod~=nil
	local iconQueue={}

	local function applyAsset(imgObj,val)
		if not (imgObj and imgObj.Parent) then return false end
		if type(val)=="string" and val~="" then
			imgObj.ImageRectSize=Vector2.zero
			imgObj.ImageRectOffset=Vector2.zero
			imgObj.Image=val
			return true
		elseif type(val)=="number" then
			imgObj.ImageRectSize=Vector2.zero
			imgObj.ImageRectOffset=Vector2.zero
			imgObj.Image="rbxassetid://"..tostring(val)
			return true
		elseif type(val)=="table" then
			local url=val.Url or val.url or val.Id or val.id
			if type(url)=="number" then url="rbxassetid://"..tostring(url) end
			if type(url)=="string" and url~="" then
				imgObj.Image=url
				imgObj.ImageRectSize=val.ImageRectSize or Vector2.zero
				imgObj.ImageRectOffset=val.ImageRectOffset or Vector2.zero
				return true
			end
		end
		return false
	end

	local function resolveRemoteIcon(imgObj,name)
		if type(iconMap)=="table" then
			local v=iconMap[name] or iconMap["lucide-"..name]
			if v and applyAsset(imgObj,v) then return true end
		end
		if lucideMod and type(lucideMod.GetAsset)=="function" then
			local ok,asset=pcall(lucideMod.GetAsset,name,48)
			if not (ok and asset) then ok,asset=pcall(lucideMod.GetAsset,name) end
			if ok and applyAsset(imgObj,asset) then return true end
		end
		return false
	end

	local function parseIconMap(src,isJson)
		local out,cnt={},0
		if isJson then
			local ok,data=pcall(S.HS.JSONDecode,S.HS,src)
			if ok and type(data)=="table" then
				local tbl=type(data.icons)=="table" and data.icons or (type(data.Assets)=="table" and data.Assets or data)
				for k,v in pairs(tbl) do
					if type(k)=="string" and (type(v)=="string" or type(v)=="number") then
						local clean=k:lower():gsub("^lucide[:%-]",""):gsub("[%s_]+","-")
						out[clean]=type(v)=="number" and ("rbxassetid://"..tostring(v)) or v
						cnt+=1
					end
				end
			end
		else
			for k,v in src:gmatch('%["([^"]+)"%]%s*=%s*"(rbxassetid://%d+)"') do
				local clean=k:lower():gsub("^lucide[:%-]",""):gsub("[%s_]+","-")
				out[clean]=v
				cnt+=1
			end
			if cnt==0 then
				for k,v in src:gmatch('["\']([%w_%-:]+)["\']%s*%]?%s*=%s*(%d+)') do
					local clean=k:lower():gsub("^lucide[:%-]",""):gsub("[%s_]+","-")
					out[clean]="rbxassetid://"..v
					cnt+=1
				end
			end
		end
		return cnt>0 and out or nil
	end

	if not iconsReady then
		task.spawn(function()
			local sources={
				{"https://raw.githubusercontent.com/dawid-scripts/Fluent/master/src/Icons.lua",false},
				{"https://raw.githubusercontent.com/evoincorp/lucideblox/master/src/modules/util/icons.json",true},
				{"https://raw.githubusercontent.com/Footagesus/Icons/main/lucide/dist/Icons.lua",false}
			}
			for _,s in ipairs(sources) do
				local raw=ctx.httpFetch(s[1])
				if raw then
					local parsed=parseIconMap(raw,s[2])
					if parsed then
						iconMap=parsed
						iconCache.map=parsed
						break
					end
				end
			end

			local missed={}
			for _,q in ipairs(iconQueue) do
				if q.img.Parent and not resolveRemoteIcon(q.img,q.name) then
					table.insert(missed,q)
				end
			end

			if #missed>0 and not lucideMod then
				local raw=ctx.httpFetch("https://raw.githubusercontent.com/mstudio45/lucide-roblox-direct/main/source.lua")
				if raw then
					local fn=loadstring(raw,"lucide")
					if fn then
						local ok,res=pcall(fn)
						if ok and type(res)=="table" and type(res.GetAsset)=="function" then
							lucideMod=res
							iconCache.lucide=res
						end
					end
				end
				for _,q in ipairs(missed) do
					if q.img.Parent then resolveRemoteIcon(q.img,q.name) end
				end
			end

			iconsReady=true
			table.clear(iconQueue)
		end)
	end

	function ctx.applyIcon(imgObj,spec,fileKey)
		if type(spec)~="string" or spec=="" then return end
		if spec:match("^rbxassetid://") or spec:match("^rbxasset://") or spec:match("^https?://") then
			imgObj.ImageRectSize=Vector2.zero
			imgObj.ImageRectOffset=Vector2.zero
			ctx.loadCustomImg(imgObj,spec,fileKey)
			return
		end
		local name=spec:lower():gsub("^lucide[:%-]",""):gsub("[%s_]+","-")
		name=ICON_ALIAS[name] or name
		if ctx.ICONS[name] then
			applyAsset(imgObj,ctx.ICONS[name])
			return
		end
		if resolveRemoteIcon(imgObj,name) then return end
		if not iconsReady then
			table.insert(iconQueue,{img=imgObj,name=name})
		end
	end

	function ctx.regConn(c,list)
		table.insert(list or ctx.conns,c)
		return c
	end

	function ctx.clearConns(list)
		for _,c in ipairs(list) do c:Disconnect() end
		table.clear(list)
	end

	function ctx.mk(cls,parent,props)
		local inst=Instance.new(cls)
		if props then
			for k,v in pairs(props) do inst[k]=v end
		end
		if parent then inst.Parent=parent end
		return inst
	end

	function ctx.tw(inst,t,p,s,d,list)
		local a=S.TS:Create(inst,TweenInfo.new(t,s or Enum.EasingStyle.Quint,d or Enum.EasingDirection.Out),p)
		if list then table.insert(list,a) end
		a:Play()
		return a
	end

	function ctx.cancelTweens(list)
		for _,a in ipairs(list) do a:Cancel() end
		table.clear(list)
	end

	function ctx.round(inst,r)
		return ctx.mk("UICorner",inst,{CornerRadius=UDim.new(0,r)})
	end

	function ctx.strokeOf(inst,col,th,trVal)
		return ctx.mk("UIStroke",inst,{
			Color=col or C.STROKE,
			Thickness=th or 1,
			Transparency=trVal or .1,
			ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		})
	end

	function ctx.addSoftGlow(target,radius,withStroke)
		local zi=math.max(1,target.ZIndex-1)
		for _,l in ipairs({{6,.93},{3.2,.86},{1.4,.78}}) do
			local g=ctx.mk("Frame",target,{
				Size=UDim2.fromScale(1,1),
				BackgroundTransparency=1,
				BorderSizePixel=0,
				Active=false,
				ZIndex=zi
			})
			ctx.round(g,radius)
			ctx.strokeOf(g,Color3.new(0,0,0),l[1],l[2])
		end
		if withStroke then
			return ctx.strokeOf(target,Color3.fromRGB(68,68,74),1,.32)
		end
	end

	function ctx.lbl(parent,txt,size,pos,col,ts,font,align,zi)
		return ctx.mk("TextLabel",parent,{
			BackgroundTransparency=1,
			Size=size,
			Position=pos,
			Text=txt,
			TextColor3=col,
			TextSize=ts,
			Font=font or Enum.Font.Gotham,
			TextXAlignment=align or Enum.TextXAlignment.Left,
			TextYAlignment=Enum.TextYAlignment.Center,
			TextTruncate=Enum.TextTruncate.AtEnd,
			ZIndex=zi or 13
		})
	end

	function ctx.hoverBg(btn,idle,over)
		btn.MouseEnter:Connect(function() ctx.tw(btn,.16,{BackgroundColor3=over},Enum.EasingStyle.Quad) end)
		btn.MouseLeave:Connect(function() ctx.tw(btn,.16,{BackgroundColor3=idle},Enum.EasingStyle.Quad) end)
	end

	function ctx.attachButtonSheen(btn,radius)
		btn.ClipsDescendants=true
		local sheen=ctx.mk("Frame",btn,{
			Size=UDim2.fromScale(1,1),
			BackgroundColor3=Color3.fromRGB(235,235,245),
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Active=false,
			ZIndex=btn.ZIndex+1
		})
		ctx.round(sheen,radius or 10)
		local grad=ctx.mk("UIGradient",sheen,{
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),
				NumberSequenceKeypoint.new(.25,.92),
				NumberSequenceKeypoint.new(.5,.78),
				NumberSequenceKeypoint.new(.75,.92),
				NumberSequenceKeypoint.new(1,1)
			})
		})

		local sheenTween=nil
		local function setSheenVis(on,cf)
			if sheenTween then sheenTween:Cancel() sheenTween=nil end
			local targetTr=on and (.82-(cf or 0)*.08) or 1
			sheenTween=ctx.tw(sheen,on and .16 or .24,{BackgroundTransparency=targetTr},Enum.EasingStyle.Quad)
		end

		local function updateAt(pos)
			local w=math.max(1,btn.AbsoluteSize.X)
			local rel=math.clamp((pos.X-btn.AbsolutePosition.X)/w,0,1)
			local cf=1-math.abs(rel-.5)*2
			grad.Offset=Vector2.new((rel-.5)*1.1,0)
			local edgeTr=1-cf*.55
			local midTr=.55-cf*.25
			grad.Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,edgeTr),
				NumberSequenceKeypoint.new(.25,midTr+.18),
				NumberSequenceKeypoint.new(.5,midTr),
				NumberSequenceKeypoint.new(.75,midTr+.18),
				NumberSequenceKeypoint.new(1,edgeTr)
			})
			setSheenVis(true,cf)
		end

		btn.InputBegan:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
				updateAt(i.Position)
			end
		end)
		btn.InputChanged:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
				updateAt(i.Position)
			end
		end)
		btn.InputEnded:Connect(function(i)
			if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
				setSheenVis(false)
			end
		end)
		btn.MouseLeave:Connect(function() setSheenVis(false) end)
	end

	function ctx.fadeOutTree(root,dur)
		for _,obj in ipairs(root:GetDescendants()) do
			if obj:IsA("UIStroke") then
				ctx.tw(obj,dur,{Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			elseif obj:IsA("GuiObject") then
				local p={}
				if obj.BackgroundTransparency<1 then p.BackgroundTransparency=1 end
				if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and obj.TextTransparency<1 then p.TextTransparency=1 end
				if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and obj.ImageTransparency<1 then p.ImageTransparency=1 end
				if next(p) then ctx.tw(obj,dur,p,Enum.EasingStyle.Quad,Enum.EasingDirection.In) end
			end
		end
	end

	function ctx.addScrollFade(sc,bgCol,zi,fadeH)
		local h=fadeH or 13
		local parent=sc.Parent
		local topF=ctx.mk("Frame",parent,{
			Size=UDim2.new(sc.Size.X.Scale,sc.Size.X.Offset,0,h+1),
			Position=UDim2.new(sc.Position.X.Scale,sc.Position.X.Offset,sc.Position.Y.Scale,sc.Position.Y.Offset-1),
			BackgroundColor3=bgCol,
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Active=false,
			ZIndex=zi
		})
		ctx.mk("UIGradient",topF,{
			Rotation=90,
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,0),
				NumberSequenceKeypoint.new(.28,.48),
				NumberSequenceKeypoint.new(.65,.84),
				NumberSequenceKeypoint.new(1,1)
			})
		})

		local botF=ctx.mk("Frame",parent,{
			AnchorPoint=Vector2.new(0,1),
			Size=UDim2.new(sc.Size.X.Scale,sc.Size.X.Offset,0,h+1),
			Position=UDim2.new(sc.Position.X.Scale,sc.Position.X.Offset,sc.Position.Y.Scale+sc.Size.Y.Scale,sc.Position.Y.Offset+sc.Size.Y.Offset+1),
			BackgroundColor3=bgCol,
			BackgroundTransparency=1,
			BorderSizePixel=0,
			Active=false,
			ZIndex=zi
		})
		ctx.mk("UIGradient",botF,{
			Rotation=90,
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),
				NumberSequenceKeypoint.new(.35,.84),
				NumberSequenceKeypoint.new(.72,.48),
				NumberSequenceKeypoint.new(1,0)
			})
		})

		local tOn,bOn=false,false
		local function update()
			if not sc.Parent then return end
			local maxY=sc.AbsoluteCanvasSize.Y-sc.AbsoluteWindowSize.Y
			local y=sc.CanvasPosition.Y
			local showT=maxY>2 and y>2
			local showB=maxY>2 and (maxY-y)>2
			if showT~=tOn then
				tOn=showT
				ctx.tw(topF,.16,{BackgroundTransparency=tOn and 0 or 1},Enum.EasingStyle.Quad)
			end
			if showB~=bOn then
				bOn=showB
				ctx.tw(botF,.16,{BackgroundTransparency=bOn and 0 or 1},Enum.EasingStyle.Quad)
			end
		end

		sc:GetPropertyChangedSignal("CanvasPosition"):Connect(update)
		sc:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(update)
		sc:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(update)
		task.defer(update)
		return update
	end

	function ctx.regSearch(parent,name,obj)
		local m=ctx.secMeta[parent]
		if m and not m.noSearch and name and ctx.rawKey(name)~="" then
			local order=#ctx.searchReg+1
			obj.LayoutOrder=order
			table.insert(ctx.searchReg,{name=name,tab=m.tab,sec=m.sec,body=parent,obj=obj,order=order})
		end
	end

	ctx.gui=ctx.mk("ScreenGui",onion,{
		Name=K.TITLE,
		ResetOnSpawn=false,
		IgnoreGuiInset=true,
		ZIndexBehavior=Enum.ZIndexBehavior.Sibling
	})
end
