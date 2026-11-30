gl.setup(NATIVE_WIDTH, NATIVE_HEIGHT)

util.no_globals()

local json = require "json"

local config = { doors = {}, test_day = 0, after = "fallback", audio = false }
local today = nil          -- {valid, year, month, day} from service

local current_key = nil    -- "<asset_name>|<audio>" currently shown
local current_type = nil   -- "video" | "image"
local current_res = nil

util.json_watch("config.json", function(new_config)
    config = new_config
    current_key = nil      -- force reload (audio setting or assets may have changed)
end)

util.data_mapper{
    ["date"] = function(data)
        today = json.decode(data)
    end;
}

-- Which day (1..24) should be shown right now? nil = fallback
local function active_day()
    local test_day = tonumber(config.test_day) or 0
    if test_day > 0 then
        return test_day
    elseif test_day < 0 then
        return nil
    end
    if not today or not today.valid or today.month ~= 12 then
        return nil
    end
    if today.day >= 1 and today.day <= 24 then
        return today.day
    end
    if today.day > 24 and config.after == "last" then
        return 24
    end
    return nil
end

local function pick_asset()
    local day = active_day()
    if day then
        for _, door in ipairs(config.doors or {}) do
            if tonumber(door.day) == day and door.file then
                return door.file.asset_name, door.file.type
            end
        end
    end
    return config.fallback.asset_name, config.fallback.type
end

local function dispose()
    if current_res then
        current_res:dispose()
        current_res = nil
    end
end

local function update()
    local name, typ = pick_asset()
    local key = name .. "|" .. tostring(config.audio)
    if key == current_key then
        return
    end
    print("switching to " .. name .. " (" .. tostring(typ) .. ")")
    dispose()
    current_key = key
    current_type = typ
    if typ == "video" then
        current_res = resource.load_video{
            file = name,
            looped = true,
            audio = config.audio,
            raw = true,
        }
    else
        current_res = resource.load_image(name)
    end
end

function node.render()
    update()
    gl.clear(0, 0, 0, 1)
    if not current_res then
        return
    end
    if current_type == "video" then
        local state, w, h = current_res:state()
        if state == "loaded" then
            local x1, y1, x2, y2 = util.scale_into(NATIVE_WIDTH, NATIVE_HEIGHT, w, h)
            current_res:place(x1, y1, x2, y2):layer(2)
        end
    else
        util.draw_correct(current_res, 0, 0, WIDTH, HEIGHT)
    end
end
