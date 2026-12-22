sub init()
    m.idleBg = m.top.findNode("idleBg")
    m.focusBg = m.top.findNode("focusBg")
    m.label = m.top.findNode("label")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    m.label.text = content.title
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    m.focusBg.opacity = f
    if f > 0.5 then
        m.label.color = "0x10161FFF"
    else
        m.label.color = "0xDCE5F2FF"
    end if
end sub
