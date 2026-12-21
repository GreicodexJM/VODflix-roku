sub init()
    m.bg = m.top.findNode("bg")
    m.bar = m.top.findNode("bar")
    m.line1 = m.top.findNode("line1")
    m.line2 = m.top.findNode("line2")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    m.line1.text = content.title
    m.line2.text = content.description
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    m.bar.opacity = f
    if f > 0.5 then
        m.bg.color = "0x1E2C44FF"
        m.line1.color = "0xFFD36BFF"
    else
        m.bg.color = "0x121B2BFF"
        m.line1.color = "0xF2F5FAFF"
    end if
end sub
