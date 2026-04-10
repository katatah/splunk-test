$ErrorActionPreference = "Stop"

$container = "splunk-local"
$appSource = "/tutorial-apps/tutorial_local"
$appTarget = "/opt/splunk/etc/apps/tutorial_local"

Write-Host "Installing tutorial app into $container ..."
docker exec -u 0 $container sh -c "rm -rf $appTarget && cp -R $appSource $appTarget && chown -R splunk:splunk $appTarget"

Write-Host "Restarting the container to load the app ..."
docker restart $container | Out-Null

Write-Host "Done."