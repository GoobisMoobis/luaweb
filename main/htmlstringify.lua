local html_renderer = {}

local function escape_html(s, is_attr)
	s = tostring(s)
	s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	if is_attr then
		s = s:gsub('"', "&quot;")
	end
	return s
end

local function attrs_to_str(props)
	if not props then
		return ""
	end
	local parts = {}
	for k, v in pairs(props) do
		if v == true then
			table.insert(parts, tostring(k))
		elseif v ~= nil and v ~= false then
			table.insert(parts, tostring(k) .. '="' .. escape_html(v, true) .. '"')
		end
	end
	if #parts == 0 then
		return ""
	end
	return " " .. table.concat(parts, " ")
end

local function array_length(t)
	if type(t) ~= "table" then
		return 0
	end
	local n = 0
	for _, _ in ipairs(t) do
		n = n + 1
	end
	return n
end

local function render_node(node)
	local t = type(node)
	if t == "string" or t == "number" then
		return escape_html(node, false)
	end
	if t ~= "table" then
		return ""
	end

	local name = node.elementName or error("node.elementName missing")
	local attrs = attrs_to_str(node.properties)

	-- Decide self-closing:
	local explicit_false = (node.__endtag == false)

	local inner = node.innerHtml
	local inner_is_empty = true
	if inner ~= nil then
		-- prefer ipairs-count because I expect innerHtml to be an array of children
		inner_is_empty = (array_length(inner) == 0)
	end

	local is_self_closing = explicit_false or (node.__endtag == nil and inner_is_empty)

	if is_self_closing then
		-- self-closing style: <tag attrs />
		return "<" .. name .. attrs .. " />"
	end

	-- otherwise render open, children (if any), and close
	local parts = { "<" .. name .. attrs .. ">" }
	if inner and array_length(inner) > 0 then
		for _, child in ipairs(inner) do
			parts[#parts + 1] = render_node(child)
		end
	end
	parts[#parts + 1] = "</" .. name .. ">"
	return table.concat(parts)
end

--- Render a root obj into a single HTML string.
--- @param root table|string|number The DOM node or an array of nodes.
--- @return string
function html_renderer.render_html(root)
	if type(root) == "table" and root.elementName then
		return render_node(root)
	end
	if type(root) == "table" then
		local out = {}
		for _, node in ipairs(root) do
			out[#out + 1] = render_node(node)
		end
		return table.concat(out)
	end
	return tostring(root or "")
end

return html_renderer
