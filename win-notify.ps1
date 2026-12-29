param(
    [string]$Title = "Claude Code",
    [string]$Message = "Done"
)

[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null

$AppId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
$EscTitle = [System.Security.SecurityElement]::Escape($Title)
$EscMsg = [System.Security.SecurityElement]::Escape($Message)

$Template = @"
<toast>
  <visual>
    <binding template="ToastText02">
      <text id="1">$EscTitle</text>
      <text id="2">$EscMsg</text>
    </binding>
  </visual>
</toast>
"@

$Xml = New-Object Windows.Data.Xml.Dom.XmlDocument
$Xml.LoadXml($Template)
$Toast = New-Object Windows.UI.Notifications.ToastNotification $Xml
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppId).Show($Toast)
