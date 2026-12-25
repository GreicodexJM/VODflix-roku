sub init()
    m.top.functionName = "runRequest"
end sub

sub runRequest()
    url = m.top.url
    method = UCase(m.top.method)
    body = m.top.body
    if body = invalid then body = ""

    result = {
        ok: false
        code: 0
        json: invalid
        text: ""
        kind: m.top.kind
        seq: m.top.seq
    }

    port = CreateObject("roMessagePort")
    xfer = CreateObject("roUrlTransfer")
    xfer.SetMessagePort(port)
    xfer.SetUrl(url)
    xfer.AddHeader("Accept", "application/json")
    xfer.RetainBodyOnError(true)
    username = m.top.username
    password = m.top.password
    if username <> invalid and username <> ""
        xfer.AddHeader("X-Vodflix-User", username)
        xfer.AddHeader("X-Vodflix-Password", password)
    end if
    accountToken = m.top.accountToken
    if accountToken <> invalid and accountToken <> ""
        xfer.AddHeader("Authorization", "Bearer " + accountToken)
    end if
    profile = m.top.profile
    if profile <> invalid and profile <> ""
        xfer.AddHeader("X-Vodflix-Profile", profile)
    end if
    pin = m.top.pin
    if pin <> invalid and pin <> ""
        xfer.AddHeader("X-Vodflix-Pin", pin)
    end if

    sent = false
    if method = "POST"
        xfer.AddHeader("Content-Type", "application/json; charset=utf-8")
        sent = xfer.AsyncPostFromString(body)
    else
        sent = xfer.AsyncGetToString()
    end if

    if sent
        event = wait(180000, port)
        if type(event) = "roUrlEvent"
            code = event.GetResponseCode()
            text = event.GetString()
            if text = invalid then text = ""
            result.code = code
            result.text = text
            result.ok = (code >= 200 and code < 300)
            if text <> ""
                parsed = ParseJson(text)
                if parsed <> invalid
                    result.json = parsed
                end if
            end if
        else
            xfer.AsyncCancel()
            result.text = "Tiempo de espera agotado"
        end if
    else
        result.text = "No se pudo iniciar la solicitud"
    end if

    m.top.response = FormatJson(result)
end sub
