_ENV = {}
function next_token(line, pos, line_num) -- match a token at line,pos
    local function m(pat)
        from, to, capture = line:find(pat, pos)
        if from then
            pos = to + 1
            return capture
        end
    end

    local function ptok(str)
        return {name=token_name[str]}
    end

    local function op2c()
        local text = m'^([<>=!]=)' or m'^(&&)' or m'^(||)'
        if text then return ptok(text) end
    end

    local function op1c_or_symbol()
        local char = m'^([%*/%%%+%-<>!=%(%){};,])'
        if char then return ptok(char) end
    end

    local function keyword_or_identifier()
        local text = m'^([%a_][%w_]*)'
        if text then
            local name = token_name[text]
            return name and {name=name} or {name='Identifier', value=text}
        end
    end

    local function integer()
        local text = m'^(%d+)%f[^%w_]'
        if text then return {name='Integer', value=tonumber(text)} end
    end

    local subst = {['\\\\'] = '\\', ['\\n'] = '\n'}

    local function qchar()
        local text = m"^'([^\\])'" or m"^'(\\[\\n])'"
        if text then
            local value = #text==1 and text:byte() or subst[text]:byte()
            return {name='Integer', value=value}
        end
    end

    local function qstr()
        local text = m'^"([^"\n]*\\?)"'
        if text then
            local value = text:gsub('()(\\.?)', function(at, esc)
                local replace = subst[esc]
                if replace then
                    return replace
                else
                    error{err='bad_escseq', line=line_num, column=pos+at-1}
                end
            end)
            return {name='String', value=value}
        end
    end

    local found = (op2c() or op1c_or_symbol() or
                   keyword_or_identifier() or integer() or qchar() or qstr())
    if found then
        return found, pos
    end
end
