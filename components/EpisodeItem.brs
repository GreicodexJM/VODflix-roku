sub init()
    m.bg = m.top.findNode("bg")
    m.bar = m.top.findNode("bar")
    m.title = m.top.findNode("title")
    m.subtitle = m.top.findNode("subtitle")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    m.title.text = content.title
    m.subtitle.text = content.description
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    m.bar.opacity = f
    if f > 0.5 then
        m.bg.color = "0x1E2C44FF"
        m.title.color = "0xFFD36BFF"
    else
        m.bg.color = "0x121B2BFF"
        m.title.color = "0xF2F5FAFF"
    end if
end sub
