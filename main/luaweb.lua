--====Helper Modules====--
local htmlstringify = require("htmlstringify")
local compiler = require("compiler")

--====Main Variables====--
local main = {}
main.__index = main
local Shared = {}
Shared.__index = Shared
local mainObj = {}
mainObj.__index = mainObj
setmetatable(mainObj, { __index = Shared })

--====Classes====--

--- @class htmlObj
--- @field htmlString string
--- @field compiledPath string | nil
--- @operator call:htmlObj
--- @field compile fun(self: htmlObj, arg0: any) Compiles an htmlObj into a file. arg[0] as the parameter.
--- @field open fun(self: htmlObj) Opens a compiled htmlObj (for local use)

--- @class sharedFunctions
--- @operator call:any
--- @field editProperties fun(self: any, mode: "r"|"w"|"w+", params?: table) Handles functionality relating to the properties of an object. Modes: "r"=read; "w"=write; "rw"=read+write; "w+"=override; "rw+"=read+override

--- @class luawebObj: sharedFunctions
--- @field __endtag boolean
--- @field html string
--- @field elementName string
--- @field properties table
--- @field innerHtml table
--- @operator call:luawebObj

--- @class luawebMainObj: luawebObj
--- @operator call:luawebMainObj
--- @field convertToHtml fun(self: luawebMainObj): htmlObj Converts a luawebMainObj into an htmlObj which can then be compiled, or the html can be edited/accessed.

--====Main Functions====--

--- Creates a new luawebMainObj object
--- @param properties? table A table of properties to apply to the object. For example, main.new({id: "foo"}) would return <html id="foo">
--- @return luawebMainObj
main.new = function(properties)
	if not properties then
		properties = {}
	end

	local html = "<html"
	for index, value in pairs(properties) do
		if tostring(index) then
			html = html .. " " .. index .. '="' .. value .. '"'
		end
	end
	html = html .. ">"

	local self = {
		__endtag = true,
		html = html,
		elementName = "html",
		properties = properties,
		innerHtml = {},
	}

	return setmetatable(self, mainObj)
end

--- Handles functionality relating to the properties of an object
--- @param self luawebObj?
--- @param mode "r"|"w"|"w+"
---  - "r"   : Read the current properties
---  - "w"   : Write to the properties table, overriding duplicate values
---  - "w+"  : Override the current properties table
--- @param properties? table Only for use in modes that allow writing to properties
function Shared:editProperties(mode, properties)
	assert(self, "Error: self returned nil. Please make sure you haven't messed up somewhere and set it to nil.")
	if mode == "r" and properties then
		error("Cannot provide params in read mode!")
	end
	if mode ~= "r" and not properties then
		error("Must provide params when in " .. mode .. " mode!")
	end

	local oldParams = {}
	if #self.properties > 0 then
		for i, v in self.properties do
			oldParams[i] = v
		end
	end

	if string.find(mode, "w") then
		if string.find(mode, "+") and properties then
			self.properties = properties
		else
			if properties then
				for key, value in pairs(properties) do
					self.properties[key] = value
				end
			end
		end
	end

	local html = "<html"
	for index, value in pairs(self.properties) do
		if tostring(index) then
			html = html .. " " .. index .. '="' .. value .. '"'
		end
	end
	html = html .. ">"
	self.html = html

	if string.find(mode, "r") then
		return oldParams
	end
end

--====HTML COMPILER====--
local htmlObjMethods = {}
htmlObjMethods.__index = htmlObjMethods

--- Converts a luawebMainObj into an HTML object
--- @param self luawebMainObj
--- @return htmlObj
function mainObj:convertToHtml()
	local fullstr = htmlstringify.render_html(self)

	return setmetatable({
		htmlString = fullstr,
		compiledPath = nil,
	}, htmlObjMethods)
end

--- Compiles an htmlObj into a file. arg[0] as the parameter.
--- @param self htmlObj
--- @param arg0 any
function htmlObjMethods:compile(arg0)
	local info = debug.getinfo(2, "S")
	local script_path = info.source:sub(2)
	local script_name = script_path:match("([^/\\]+)$")

	if string.sub(arg0, -4) == ".lua" then
		error('File extension for "' .. script_name .. '" should be .luaweb, not .lua')
	end
	compiler.fileify(
		string.sub(arg0, -string.len(script_name), string.len(arg0) - 7) .. ".html",
		self.htmlString,
		"formatter.py"
	)
	self.compiledPath = string.sub(arg0, -string.len(script_name), string.len(arg0) - 7) .. ".html"
end

-- Opens a compiled htmlObj (for local use)
--- @param self htmlObj
function htmlObjMethods:open()
	if self.compiledPath ~= nil then
		compiler.open_file(self.compiledPath)
	else
		error('Cannot use "open" method on an uncompiled htmlObj!')
	end
end

return main
