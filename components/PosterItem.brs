sub init()
    m.poster = m.top.findNode("poster")
    m.title = m.top.findNode("title")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content <> invalid
        m.poster.uri = content.HDPosterUrl
        m.title.text = content.Title
    end if
end sub

sub focusChanged()
    if m.top.focusPercent > 0.5
        m.title.color = "0xFFD36BFF"
    else
        m.title.color = "0xF2F5FAFF"
    end if
end sub
