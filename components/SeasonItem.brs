sub init()
    m.bg = m.top.findNode("bg")
    m.bar = m.top.findNode("bar")
    m.label = m.top.findNode("label")
    m.selected = false
    m.focusPercent = 0
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    m.label.text = content.title
    m.selected = false
    if content.hasField("selected") then m.selected = content.selected
    applyState()
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    m.focusPercent = f
    applyState()
end sub

sub applyState()
    if m.selected then
        m.bg.color = "0xF5B841FF"
        m.label.color = "0x10161FFF"
        m.bar.opacity = 0
    else
        if m.focusPercent > 0.5 then
            m.bg.color = "0x1E2C44FF"
            m.label.color = "0xFFD36BFF"
        else
            m.bg.color = "0x162131FF"
            m.label.color = "0xDCE5F2FF"
        end if
        m.bar.opacity = m.focusPercent
    end if
end sub
