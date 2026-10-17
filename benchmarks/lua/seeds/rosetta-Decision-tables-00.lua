function promptYN(q)
    local ans = '?'
    repeat
        io.write(q..'? ')
        ans = string.upper(io.read())
    until ans == 'Y' or ans == 'N'
    return ans == 'Y'
end
function getCharAt(s,i)
    return string.sub(s,i,i)
end
conditions = {
    {"Printer prints", "NNNNYYYY"},
    {"A red light is flashing", "YYNNYYNN"},
    {"Printer is recognized by computer", "NYNYNYNY"},
}
actions = {
    {"Check the power cable", "NNYNNNNN"},
    {"Check the printer-computer cable", "YNYNNNNN"},
    {"Ensure printer software is installed", "YNYNYNYN"},
    {"Check/replace ink", "YYNNNYNN"},
    {"Check for paper jam", "NYNYNNNN"},
}
nc = #conditions
