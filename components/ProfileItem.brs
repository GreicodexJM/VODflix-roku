sub init()
    m.frame = m.top.findNode("frame")
    m.bg = m.top.findNode("bg")
    m.initial = m.top.findNode("initial")
    m.name = m.top.findNode("name")
    m.role = m.top.findNode("role")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    title = content.title
    m.initial.text = UCase(Left(title, 1))
    m.name.text = title
    m.role.text = content.description
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    m.frame.opacity = f
    if f > 0.5 then
        m.bg.color = "0x26384FFF"
        m.name.color = "0xFFD36BFF"
        m.initial.color = "0xFFD36BFF"
    else
        m.bg.color = "0x162131FF"
        m.name.color = "0xF2F5FAFF"
        m.initial.color = "0xF2F5FAFF"
    end if
end sub
