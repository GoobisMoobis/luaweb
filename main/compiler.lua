local compiler = {}

compiler.open_file = function(path)
	--selene: allow(incorrect_standard_library_use)
	local sep = package.config:sub(1, 1)
	if sep == "\\" then
		os.execute('start "" "' .. path .. '"')
	else
		os.execute('xdg-open "' .. path .. '" 2>/dev/null || open "' .. path .. '"')
	end
end

compiler.fileify = function(output_path, str, formatter)
	local outfile, err = io.open(output_path, "w")

	if err or outfile == nil then
		error('Error writing to "' .. output_path .. '". Error: ' .. err)
	end

	outfile:write(str)
	outfile:close()

	os.execute("python " .. formatter .. " " .. '"' .. output_path .. '"')
end

return compiler
