param(
    [switch]$UseRedditUrl = $false
)

$OutputEncoding = [Console]::OutputEncoding = [Console]::InputEncoding  = New-Object System.Text.UTF8Encoding $false
[xml]$rss = [Console]::In.ReadToEnd().Trim()

foreach ($item in $rss.rss.channel.item) {
    $body = [System.Net.WebUtility]::HtmlDecode($item.description)

    if ($UseRedditUrl -and $body -match '(?:https://)?redd\.it/\w+') {
        $link = $Matches[0]

        if ($link -notmatch '^https://')
        {
            $link = "https://$link"
        }

        $item.link = $link
    }

    $title = ($body -split ' is free! See the /r/FreeGameFindings thread below', 2)[0]
    $title = ($title -split "\n", 2)[0]
    $title = [System.Net.WebUtility]::HtmlEncode($title).Trim()
    $elem = $item["title"]

    if ($elem) {
        $elem.RemoveAll()
    } else {
        $elem = $rss.CreateElement("title")
        [void]$item.PrependChild($elem)
    }

    $elem.InnerText = $title
}

$settings = New-Object System.Xml.XmlWriterSettings
$settings.OmitXmlDeclaration = $true

Write-Output '<?xml version="1.0" encoding="utf-8"?>'
$writer = [System.Xml.XmlWriter]::Create([Console]::Out, $settings)
$rss.Save($writer)
$writer.Flush()
$writer.Close()
