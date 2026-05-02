--[[

    Made by m0tory
    Last updated on 4/21/2026

    If you make any improvements feel free to DM me and I'll update the github

]]

-- // Config

getgenv().safeHookmetamethod = {

    ["overwriteProxyMetatable"] = true,  --[[
        leave this as true if you want to prevent yourself from getting kicked by adonis
        for any "Proxy metaMethod 0x0000" detections 
    ]]
    ["setProxyOnce"] = false, --[[
        true should be fine for most games, the only case
        that it wouldn't be is if the game uses newproxy at any other
        point besides their Anti-Cheat (generally unlikely)

        false is less likely to cause detections
    ]]

    ["disableWhenRunningLuArmor"] = true --[[
        when running some luarmor scripts it'll just break the game completely 
        if you have this running at the same time, so if you leave this as true
        it'll revert hookmetamethod to the default when it detects a luarmor script loading
    ]]
        
}

-- // Config

local config = getgenv().safeHookmetamethod 

local hasSet = false

local originalHookmetamethod = hookmetamethod

local emptyFunction = function() end

local newHookmetamethod = function(object, metaMethod, newFunction)

    return originalHookmetamethod(object, metaMethod, newcclosure(function(self, ...)
        
        local args = {...}
        local method = getnamecallmethod()

        if not self then
            
            error("missing argument #1 (Instance expected)")

        end

        if config.overwriteProxyMetatable and typeof(self) == "userdata" then 

            if config.setProxyOnce and hasSet then
                return
            end
        
            hasSet = true
   
            setrawmetatable(self, {
                __newindex = emptyFunction,
                __index = emptyFunction,
                __tostring = emptyFunction,
                __unm = emptyFunction,
                __add = emptyFunction,
                __sub = emptyFunction,
                __mul = emptyFunction,
                __div = emptyFunction,
                __mod = emptyFunction,
                __pow = emptyFunction,
                __len = emptyFunction,
                __eq = emptyFunction,
                __lt = emptyFunction,
                __le = emptyFunction,
                __concat = emptyFunction,
                __call = emptyFunction,
                __metatable = "The metatable is locked"
            })

        end

        local binded = self[method]

        if not binded then
            
            self[method]() -- should error with whatever message the ac is expecting

        end

        return newFunction(self, table.unpack(args))
        
    end))

end

if config.disableWhenRunningLuArmor then
    
    local old
    old = hookfunction(game.HttpGet, function(self, url)
        
        if string.find(url:lower(), "luarmor") then

            getgenv().hookmetamethod = originalHookmetamethod

        end

        return old(self, url)

    end)

end

getgenv().hookmetamethod = newHookmetamethod

wait(1)

local got
got = hookmetamethod(game, "__namecall", function (self, ...)

    local args = {...}
    local method = getnamecallmethod()

    return got(self, unpack(args))
    
end)
