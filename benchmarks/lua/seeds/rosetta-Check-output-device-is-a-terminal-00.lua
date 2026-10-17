local function isTTY ( fd )
    fd = tonumber( fd ) or 1
    local ok, err, errno = unistd.isatty( fd )
    return ok and true or false
end
