Ryxlo = Ryxlo or {}
Ryxlo.Math = {}
Ryxlo.Table = {}
Ryxlo.String = {}

---Print a formatted info message to console
---@param ... any
function Ryxlo.Print(...)
    local args = { ... }
    for i = 1, #args do
        args[i] = tostring(args[i])
    end
    print(('^5[ryxlo_lib]^7 %s'):format(table.concat(args, ' ')))
end

---Print a debug message if Config.Debug is enabled
---@param ... any
function Ryxlo.Debug(...)
    if not Config or not Config.Debug then return end
    local args = { ... }
    for i = 1, #args do
        args[i] = tostring(args[i])
    end
    print(('^3[ryxlo_lib:debug]^7 %s'):format(table.concat(args, ' ')))
end

---Round a number to the given decimal places
---@param num number
---@param decimals? number
---@return number
function Ryxlo.Math.Round(num, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

---Deep copy a table
---@param tbl table
---@return table
function Ryxlo.Table.DeepCopy(tbl)
    if type(tbl) ~= 'table' then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[Ryxlo.Table.DeepCopy(k)] = Ryxlo.Table.DeepCopy(v)
    end
    return copy
end

---Check if a table contains a value
---@param tbl table
---@param val any
---@return boolean
function Ryxlo.Table.Contains(tbl, val)
    if type(tbl) ~= 'table' then return false end
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end

---Count elements in a dictionary or array table
---@param tbl table
---@return number
function Ryxlo.Table.Count(tbl)
    if type(tbl) ~= 'table' then return 0 end
    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

---Trim leading and trailing whitespace
---@param str string
---@return string
function Ryxlo.String.Trim(str)
    if type(str) ~= 'string' then return '' end
    return (str:gsub('^%s*(.-)%s*$', '%1'))
end

---Split a string by separator
---@param str string
---@param sep? string
---@return string[]
function Ryxlo.String.Split(str, sep)
    local result = {}
    local pattern = ('([^%s]+)'):format(sep or '%s')
    for match in string.gmatch(str, pattern) do
        result[#result + 1] = match
    end
    return result
end
