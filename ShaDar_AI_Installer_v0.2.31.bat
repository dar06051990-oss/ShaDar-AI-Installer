@echo off
setlocal DisableDelayedExpansion
set "SHADAR_MANAGER_FILE=%~f0"
set "SHADAR_CHECK="
set "SHADAR_SMOKE_TEST="
if /i "%~1"=="--check" goto check
where powershell.exe >nul 2>nul || (echo Windows PowerShell 5.1 is required. & pause & exit /b 1)
start "" powershell.exe -NoLogo -NoProfile -STA -WindowStyle Hidden -Command "$ErrorActionPreference='Stop';try{$t=[IO.File]::ReadAllText($env:SHADAR_MANAGER_FILE,[Text.Encoding]::UTF8);$tag='# === SHADAR POWERSHELL PAYLOAD ===';$i=$t.LastIndexOf($tag);if($i -lt 0){throw 'Missing payload'};& ([ScriptBlock]::Create($t.Substring($i+$tag.Length)))}catch{Add-Type -AssemblyName System.Windows.Forms;[void][System.Windows.Forms.MessageBox]::Show(($_.ToString()+[Environment]::NewLine+$_.ScriptStackTrace),'ShaDar AI Installer - Error');exit 1}"
if errorlevel 1 (echo Cannot start PowerShell. & pause & exit /b 1)
exit /b 0
:check
powershell.exe -NoLogo -NoProfile -Command "$ErrorActionPreference='Stop';try{$t=[IO.File]::ReadAllText($env:SHADAR_MANAGER_FILE,[Text.Encoding]::UTF8);$tag='# === SHADAR POWERSHELL PAYLOAD ===';$i=$t.LastIndexOf($tag);if($i -lt 0){throw 'Missing payload'};[void][ScriptBlock]::Create($t.Substring($i+$tag.Length));Write-Host 'PowerShell syntax: OK';exit 0}catch{Write-Host $_;exit 1}"
exit /b %ERRORLEVEL%
# === SHADAR POWERSHELL PAYLOAD ===
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$utf8 = New-Object System.Text.UTF8Encoding($false)
$script:busy = $false
$script:packageManager = 'uv'
$script:cancel = $false
$script:proc = $null
$script:ok = 0
$script:bad = 0
$script:skip = 0
$script:unsafeChange = $false
$script:protected = @('torch','torchvision','torchaudio')
$script:logDir = Join-Path $env:LOCALAPPDATA 'ShaDar\AI Installer\logs'
[void][IO.Directory]::CreateDirectory($script:logDir)
$script:logPath = Join-Path $script:logDir ('manager-{0}-{1}.log' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),$PID)
$bg = [Drawing.Color]::FromArgb(24,27,34)
$panelColor = [Drawing.Color]::FromArgb(37,42,52)
$fg = [Drawing.Color]::FromArgb(235,238,244)
$muted = [Drawing.Color]::FromArgb(174,184,199)
$accent = [Drawing.Color]::FromArgb(52,88,157)
$form = New-Object Windows.Forms.Form
$form.Text = 'ShaDar AI Installer 0.2.31 (Preview)'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object Drawing.Size(1040,822)
$form.MinimumSize = New-Object Drawing.Size(1056,861)
$form.BackColor = $bg
$form.ForeColor = $fg
$form.Font = New-Object Drawing.Font('Segoe UI',10)
$form.AutoScaleMode = 'Dpi'
function Add-Label([string]$text,[int]$x,[int]$y,[int]$w,[int]$h=24) {
$c = New-Object Windows.Forms.Label
$c.Text=$text; $c.Location=New-Object Drawing.Point($x,$y); $c.Size=New-Object Drawing.Size($w,$h)
$c.ForeColor=$fg; $form.Controls.Add($c); return $c
}
function Add-Button([string]$text,[int]$x,[int]$y,[int]$w,[int]$h=34) {
$c=New-Object Windows.Forms.Button
$c.Text=$text; $c.Location=New-Object Drawing.Point($x,$y); $c.Size=New-Object Drawing.Size($w,$h)
$c.FlatStyle='Flat'; $c.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(66,75,92)
$c.BackColor=$panelColor; $c.ForeColor=$fg; $c.UseVisualStyleBackColor=$false
$form.Controls.Add($c); return $c
}
function Add-Combo([int]$x,[int]$y,[int]$w,[bool]$editable=$false) {
$c=New-Object Windows.Forms.ComboBox
$c.Location=New-Object Drawing.Point($x,$y); $c.Size=New-Object Drawing.Size($w,30)
$c.BackColor=$panelColor; $c.ForeColor=$fg
if ($editable) {$c.DropDownStyle='DropDown'} else {$c.DropDownStyle='DropDownList'}
$form.Controls.Add($c); return $c
}
function Add-Check([string]$text,[int]$x,[int]$y,[int]$w,[bool]$checked=$false) {
$c=New-Object Windows.Forms.CheckBox
$c.Location=New-Object Drawing.Point($x,$y); $c.Size=New-Object Drawing.Size($w,27)
$c.Text=$text; $c.ForeColor=$fg; $c.Checked=$checked; $form.Controls.Add($c); return $c
}
$heading=Add-Label 'ShaDar  /  AI Installer' 20 12 990 35
$heading.Font=New-Object Drawing.Font('Segoe UI',18,[Drawing.FontStyle]::Bold)
$navComfy=Add-Button 'ComfyUI' 20 48 160 30
$navForge=Add-Button 'Forge' 190 48 160 30
$navSystem=Add-Button 'Система' 360 48 160 30
$navLibrary=Add-Button 'Сборки' 530 48 160 30
$navMaint=Add-Button 'Управление сборкой' 700 48 320 30
$navComfy.BackColor=$accent
$comfyBefore=@($form.Controls | ForEach-Object {$_})
# Three independent groups: existing environment, fresh install and launcher.
function Add-Section([string]$text,[int]$y) {
$label=Add-Label $text 20 $y 1000 23
$label.ForeColor=[Drawing.Color]::FromArgb(149,184,255)
$label.Font=New-Object Drawing.Font('Segoe UI',10,[Drawing.FontStyle]::Bold)
}
Add-Section '1. ОБСЛУЖИВАНИЕ СУЩЕСТВУЮЩЕЙ СБОРКИ' 81
[void](Add-Label 'Папка ComfyUI (с main.py):' 20 106 680)
$rootBox=Add-Combo 20 130 740 $true
$choose=Add-Button 'Выбрать...' 770 127 115
$scan=Add-Button 'Найти на дисках' 893 127 127
[void](Add-Label 'Интерпретатор выбранной сборки:' 20 164 680)
$pythonBox=Add-Combo 20 188 740 $false
$refresh=Add-Button 'Обновить список' 770 185 250
$update=Add-Button 'Обновить ComfyUI' 20 222 240 34
$nodeInstall=Add-Button 'Установить ноду' 270 222 240 34
$nodesUpdate=Add-Button 'Обновить ноды' 520 222 240 34
$deps=Add-Button 'Зависимости нод / ядра' 770 222 250 34
$withDeps=Add-Check 'Зависимости при обновлении' 20 262 300 $true
$builds=Add-Check 'Разрешить сборку зависимостей из исходников (доверенные проекты)' 328 262 680 $false
$comfyRun=Add-Button 'Запустить ComfyUI' 520 294 500 34
$addonInstall=Add-Button 'Установить Manager / Crystools' 20 294 310 34
$existingHint=Add-Label 'PyTorch защищён.' 345 301 170 24
$existingHint.ForeColor=$muted
Add-Section '2. НОВАЯ УСТАНОВКА — не изменяет существующее окружение' 337
[void](Add-Label 'Python' 20 367 80)
$pyVersion=Add-Combo 102 364 124 $true
[void]$pyVersion.Items.AddRange(@('3.13.12','3.13','3.14','3.15','3.12','3.11','3.10'))
$pyVersion.Text='3.13.12'
[void](Add-Label 'PyTorch' 242 367 90)
$torchChoice=Add-Combo 334 364 233
[void]$torchChoice.Items.AddRange(@('Latest stable','Latest nightly','Конкретная версия'))
$torchChoice.SelectedIndex=0
[void](Add-Label 'CUDA' 586 367 65)
$cudaChoice=Add-Combo 650 364 110 $true
[void]$cudaChoice.Items.AddRange(@('cu134','cu132','cu130','cu129','cu128','cu126','cu124','cu121','cu118','cu117','cu116','cu115','cu113','cu111','cu110','cu102','cu101','cu100','cu92','cu91','cu90','cu80','cu75','cpu'))
$cudaChoice.Text='cu130'
$install=Add-Button 'Установить ComfyUI' 770 361 250
$install.BackColor=$accent
[void](Add-Label 'Канал' 20 406 80)
$torchChannel=Add-Combo 102 403 124
[void]$torchChannel.Items.AddRange(@('Stable','Nightly'))
$torchChannel.SelectedIndex=0
[void](Add-Label 'Версия' 242 406 90)
$torchVersion=Add-Combo 334 403 426 $true
$versionsRefresh=Add-Button 'Получить версии PyTorch' 770 400 250
$versionsHint=Add-Label 'Latest: uv подберёт совместимые torch, torchvision и torchaudio.' 20 437 1000 24
$versionsHint.ForeColor=$muted
$addManager=Add-Check 'Установить ComfyUI-Manager (Git)' 20 467 320 $true
$addCrystools=Add-Check 'Установить Crystools' 345 467 330 $true
Add-Section '3. НАСТРОЙКИ BAT ЗАПУСКА' 502
[void](Add-Label 'Порт' 20 533 65)
$portBox=New-Object Windows.Forms.NumericUpDown
$portBox.Location=New-Object Drawing.Point(102,530); $portBox.Size=New-Object Drawing.Size(124,29)
$portBox.Minimum=1; $portBox.Maximum=65535; $portBox.Value=8188; $portBox.BackColor=$panelColor; $portBox.ForeColor=$fg
$form.Controls.Add($portBox)
$autoBrowser=Add-Check 'Открывать браузер' 242 529 205 $false
$launchCpu=Add-Check 'Запуск на CPU' 460 529 300 $false
$launch=Add-Button 'Создать BAT запуска' 770 527 250
[void](Add-Label 'Доп. флаги' 20 569 110)
$launchArgs=New-Object Windows.Forms.TextBox
$launchArgs.Location=New-Object Drawing.Point(134,566);$launchArgs.Size=New-Object Drawing.Size(390,29)
$launchArgs.BackColor=$panelColor;$launchArgs.ForeColor=$fg;$form.Controls.Add($launchArgs)
$comfyArgEdit=Add-Button 'Аргументы...' 534 563 226 34
$logOpen=Add-Button 'Папка журналов' 770 563 250 34
$comfyControls=@($form.Controls | Where-Object {$comfyBefore -notcontains $_ -and $_ -ne $logOpen})
$sysBefore=@($form.Controls | ForEach-Object {$_})
Add-Section 'ПОДГОТОВКА WINDOWS — только недостающие компоненты' 88
$sysNames=@('WinGet','Git','uv','Visual C++ Runtime','MSVC Build Tools','Windows SDK','CUDA Toolkit','Link Shell Extension')
$sysLabels=@()
for($i=0;$i -lt $sysNames.Count;$i++){
$y=125+40*$i
[void](Add-Label $sysNames[$i] 20 $y 220)
$sysLabels+=Add-Label 'Не проверено' 240 $y 770
}
$sysCheck=Add-Button 'Проверить систему' 20 452 240
$sysBasic=Add-Button 'Установить Git / uv / VC++' 270 452 300
$sysCompiler=Add-Button 'Установить C++ Build Tools + SDK' 580 452 440
[void](Add-Label 'Версия CUDA Toolkit (пусто = доступная):' 20 495 390)
$sysCudaVersion=Add-Combo 420 491 140 $true
$sysCuda=Add-Button 'Установить CUDA Toolkit' 580 489 440
$sysLinks=Add-Button 'Официальные загрузки (без WinGet)' 20 532 340
$sysDriver=Add-Button 'Драйвер NVIDIA (сайт)' 370 532 275
$sysCache=Add-Button 'Очистить кэш...' 20 570 275
[void](Add-Label 'Кэш uv, pip и компиляции GPU. SDK и CUDA Toolkit необязательны.' 310 575 710 25)
$sysLse=Add-Button 'Установить Link Shell Extension' 655 532 365
$sysControls=@($form.Controls | Where-Object {$sysBefore -notcontains $_})
$forgeBefore=@($form.Controls | ForEach-Object {$_})
Add-Section 'FORGE — независимые сборки' 88
[void](Add-Label 'Папка Forge (launch.py):' 20 116 700)
$forgePath=Add-Combo 20 140 740 $true
$forgeChoose=Add-Button 'Выбрать...' 770 137 115
$forgeScan=Add-Button 'Найти на дисках' 893 137 127
$forgeUpdate=Add-Button 'Обновить Forge' 20 181 325
$forgeDeps=Add-Button 'Зависимости ядра' 355 181 325
$forgeRun=Add-Button 'Запустить Forge' 690 181 145
$forgeRunShaDar=Add-Check 'BAT ShaDar' 845 185 175 $false
Add-Section 'НОВАЯ УСТАНОВКА — новая пустая папка' 232
[void](Add-Label 'Вариант Forge' 20 262 220)
$forgeType=Add-Combo 20 287 320
[void]$forgeType.Items.AddRange(@('Forge Neo','Forge Classic','Forge original (lllyasviel)','Forge Neo (torch / experimental)'));$forgeType.SelectedIndex=0
[void](Add-Label 'Python' 360 262 150)
$forgePy=Add-Combo 360 287 150 $true
[void]$forgePy.Items.AddRange(@('3.13.12','3.13','3.14','3.15','3.12','3.11','3.10'));$forgePy.Text='3.13.12'
$forgeInstall=Add-Button 'Установить Forge' 770 282 250 38;$forgeInstall.BackColor=$accent
[void](Add-Label 'PyTorch:' 20 330 75)
$forgeTorch=Add-Combo 100 326 180
[void]$forgeTorch.Items.AddRange(@('Штатный','Stable','Nightly'));$forgeTorch.SelectedIndex=0
[void](Add-Label 'CUDA' 290 330 60)
$forgeCuda=Add-Combo 350 326 110 $true
[void]$forgeCuda.Items.AddRange(@('cu134','cu132','cu130','cu129','cu128','cu126','cu124','cu121','cu118','cu117','cu116','cu115','cu113','cu111','cu110','cu102','cu101','cu100','cu92','cu91','cu90','cu80','cu75','cpu'));$forgeCuda.Text='cu130'
[void](Add-Label 'Версия (пусто = latest)' 470 330 190)
$forgeTorchVersion=Add-Combo 665 326 355 $true
$forgeResume=Add-Button 'Продолжить установку' 20 365 345
$forgeComHint=Add-Label 'Штатный: версии автора.' 380 369 340 25
$forgeCudaRefresh=Add-Button 'Получить версии PyTorch' 770 365 250
$forgeComHint.ForeColor=$muted
Add-Section 'BAT ЗАПУСКА' 402
[void](Add-Label 'Порт' 20 435 80)
$forgePort=New-Object Windows.Forms.NumericUpDown;$forgePort.Location=New-Object Drawing.Point(102,431);$forgePort.Size=New-Object Drawing.Size(124,29);$forgePort.Minimum=1;$forgePort.Maximum=65535;$forgePort.Value=7860;$form.Controls.Add($forgePort)
# Internal compatibility value, not a visible control.
$forgeBrowser=New-Object Windows.Forms.CheckBox;$forgeBrowser.Checked=$false
$forgeNoProxy=Add-Check 'Обход прокси для localhost (NO_PROXY)' 245 432 515 $true
$script:forgeProxyRoot=''
$script:forgeChoiceRoot='';$script:syncForgeChoice=$false
$forgeLauncher=Add-Button 'Создать BAT запуска' 770 428 250
[void](Add-Label 'Доп. флаги' 20 474 110)
$forgeFlags=New-Object Windows.Forms.TextBox;$forgeFlags.Location=New-Object Drawing.Point(135,471);$forgeFlags.Size=New-Object Drawing.Size(440,29);$forgeFlags.BackColor=$panelColor;$forgeFlags.ForeColor=$fg;$form.Controls.Add($forgeFlags)
$forgeArgEdit=Add-Button 'Аргументы...' 585 468 190 34
$forgeEditShaDar=Add-Check 'BAT ShaDar' 790 472 230 $false
$forgeExtInstall=Add-Button 'Установить расширение' 20 511 245
$forgeExtUpdate=Add-Button 'Обновить расширения' 275 511 245
$forgeExtDeps=Add-Check 'Зависимости расширений' 530 514 470 $false
[void](Add-Label 'Git не переключает ветку. Обычный launch.py может самостоятельно менять зависимости.' 20 555 1000 35)
$forgeControls=@($form.Controls | Where-Object {$forgeBefore -notcontains $_})
$libraryBefore=@($form.Controls | ForEach-Object {$_})
Add-Section 'УСТАНОВЛЕННЫЕ СБОРКИ — ComfyUI и Forge' 88
$libScan=Add-Button 'Поиск на всех дисках' 20 120 255
$libAdd=Add-Button 'Добавить вручную' 285 120 240
$libForget=Add-Button 'Убрать из списка' 535 120 230
$libFolder=Add-Button 'Открыть папку' 775 120 245
$libList=New-Object Windows.Forms.ListView
$libList.Location=New-Object Drawing.Point(20,163);$libList.Size=New-Object Drawing.Size(1000,310)
$libList.View='Details';$libList.FullRowSelect=$true;$libList.MultiSelect=$false;$libList.HideSelection=$false;$libList.BackColor=$panelColor;$libList.ForeColor=$fg
[void]$libList.Columns.Add('Программа',205);[void]$libList.Columns.Add('Путь',625);[void]$libList.Columns.Add('Окружение',155);$form.Controls.Add($libList)
$libService=Add-Button 'Обслуживание' 20 486 250
$libLaunch=Add-Button 'Запустить сборку' 280 486 250
$libLink=Add-Button 'Создать ссылки внутри папки моделей' 540 486 480
$libImport=Add-Button 'Импортировать ссылки из другой сборки' 540 530 480
$libManage=Add-Button 'Версии / venv / настройки' 20 530 510
[void](Add-Label 'Поиск не переходит по ссылкам. Убрать из списка — не удаляет файлы.' 20 570 1000 26)
$libraryControls=@($form.Controls | Where-Object {$libraryBefore -notcontains $_})
$maintBefore=@($form.Controls | ForEach-Object {$_})
Add-Section 'УПРАВЛЕНИЕ СБОРКОЙ — версии, окружения и настройки' 88
$maintBuild=Add-Combo 20 120 820
$maintRefresh=Add-Button 'Обновить список' 850 117 170
$script:maintEntries=@();$script:maintEnvs=@()
Add-Section '1. ВЕРСИЯ ЯДРА' 158
$maintCore=Add-Label 'Ядро: —' 20 187 760
$maintHistory=Add-Label 'История: —' 790 187 230
$maintVersion=Add-Button 'Выбрать версию / тег / коммит' 20 216 330
$maintRollback=Add-Button 'История / откат ядра' 360 216 330
$maintPoint=Add-Button 'Создать точку отката' 700 216 320
Add-Section '2. ВИРТУАЛЬНЫЕ ОКРУЖЕНИЯ — создание, пересоздание и PyTorch' 258
$maintEnv=Add-Combo 20 288 1000
$maintActive=Add-Label 'Активное окружение: —' 20 320 1000
$maintCreate=Add-Button 'Создать venv' 20 350 192
$maintRecreate=Add-Button 'Пересоздать venv' 222 350 192
$maintTorch=Add-Button 'Сменить PyTorch' 424 350 192
$maintActivate=Add-Button 'Сделать активным' 626 350 192
$maintRemove=Add-Button 'Удалить неактивное' 828 350 192
$maintCheck=Add-Button 'Проверить пакеты' 20 390 245
$maintExport=Add-Button 'Экспорт пакетов' 275 390 245
$maintCmd=Add-Button 'Открыть CMD в venv' 530 390 245
$maintEnvFolder=Add-Button 'Открыть папку venv' 785 390 235
Add-Section '3. НАСТРОЙКИ И РЕЗЕРВНЫЕ КОПИИ' 434
$maintBackup=Add-Button 'Создать ZIP настроек' 20 465 245
$maintRestore=Add-Button 'Восстановить ZIP' 275 465 245
$maintTransfer=Add-Button 'Перенос расширений и нод' 530 465 245
$maintMigrate=Add-Button 'Миграция настроек Forge' 785 465 235
[void](Add-Label 'Откат ядра не откатывает пакеты. ZIP содержит настройки и метаданные, но не модели, venv или код.' 20 554 1000 42)
$maintControls=@($form.Controls | Where-Object {$maintBefore -notcontains $_})
function Set-Page([string]$page){
foreach($c in $comfyControls){$c.Visible=($page -eq 'comfy')};foreach($c in $sysControls){$c.Visible=($page -eq 'system')};foreach($c in $forgeControls){$c.Visible=($page -eq 'forge')}
foreach($c in $maintControls){$c.Visible=($page -eq 'maintenance')};$navMaint.BackColor=if($page -eq 'maintenance'){$accent}else{$panelColor}
foreach($c in $libraryControls){$c.Visible=($page -eq 'library')};$navLibrary.BackColor=if($page -eq 'library'){$accent}else{$panelColor}
$navComfy.BackColor=if($page -eq 'comfy'){$accent}else{$panelColor};$navSystem.BackColor=if($page -eq 'system'){$accent}else{$panelColor};$navForge.BackColor=if($page -eq 'forge'){$accent}else{$panelColor}
}
Set-Page 'comfy'
$stop=Add-Button 'Остановить' 520 606 240 34
$stop.BackColor=[Drawing.Color]::FromArgb(112,51,60); $stop.Enabled=$false
$quit=Add-Button 'Выход' 770 606 250 34
$status=Add-Label 'Готово к работе' 20 611 490 40
$status.ForeColor=$muted
$bar=New-Object Windows.Forms.ProgressBar
$bar.Location=New-Object Drawing.Point(20,657);$bar.Size=New-Object Drawing.Size(1000,8);$bar.Anchor='Top,Left,Right';$form.Controls.Add($bar)
$log=New-Object Windows.Forms.RichTextBox
$log.Location=New-Object Drawing.Point(20,675);$log.Size=New-Object Drawing.Size(1000,127)
$log.Anchor='Top,Bottom,Left,Right';$log.ReadOnly=$true;$log.WordWrap=$false
$log.BackColor=[Drawing.Color]::FromArgb(15,18,24);$log.ForeColor=$fg;$log.BorderStyle='FixedSingle';$log.Font=New-Object Drawing.Font('Consolas',10)
$form.Controls.Add($log)
$inputs=@($addManager,$addCrystools,$addonInstall,$rootBox,$pythonBox,$choose,$scan,$refresh,$pyVersion,$torchChoice,$cudaChoice,$torchChannel,$torchVersion,$versionsRefresh,$portBox,$autoBrowser,$launchCpu,$launchArgs,$withDeps,$builds,$install,$launch,$update,$nodeInstall,$nodesUpdate,$deps,$comfyRun,$logOpen,$quit)
$inputs+=@($navComfy,$navForge,$navSystem,$sysCheck,$sysBasic,$sysCompiler,$sysCudaVersion,$sysCuda,$sysLinks,$sysDriver,$forgePath,$forgeChoose,$forgeUpdate,$forgeDeps,$forgeRun,$forgeType,$forgePy,$forgeInstall,$forgePort,$forgeBrowser,$forgeNoProxy,$forgeLauncher,$forgeFlags,$forgeExtInstall,$forgeExtUpdate,$forgeExtDeps)
$inputs+=@($comfyArgEdit,$forgeArgEdit,$forgeEditShaDar,$forgeRunShaDar,$navMaint,$libManage,$maintBuild,$maintRefresh,$maintVersion,$maintRollback,$maintPoint,$maintEnv,$maintCreate,$maintRecreate,$maintTorch,$maintActivate,$maintRemove,$maintCheck,$maintExport,$maintCmd,$maintEnvFolder,$maintBackup,$maintRestore,$maintTransfer)
$inputs+=@($navLibrary,$libScan,$libAdd,$libForget,$libFolder,$libList,$libService,$libLaunch,$libLink,$libImport,$forgeScan,$forgeResume,$forgeTorch,$forgeCuda,$forgeTorchVersion,$forgeCudaRefresh,$sysLse,$sysCache)
$script:libraryPath=Join-Path $env:LOCALAPPDATA 'ShaDar\AI Installer\installations.json'
$script:loadingLibrary=$true
$script:registry=@{}
$script:versionListKey=''
$script:versionCache=@{}
$script:cudaIndexCache=@{}
$script:syncCuda=$false
function Log([string]$s) {
$line='[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'),$s
if ($log.TextLength -gt 180000) { $log.Select(0,60000);$log.SelectedText='' }
$log.AppendText($line+[Environment]::NewLine);$log.SelectionStart=$log.TextLength;$log.ScrollToCaret()
try {[IO.File]::AppendAllText($script:logPath,$line+[Environment]::NewLine,$utf8)} catch { }
}
function Ask([string]$s) {
return ([Windows.Forms.MessageBox]::Show($form,$s,'ShaDar AI Installer','YesNo','Question',[Windows.Forms.MessageBoxDefaultButton]::Button2) -eq 'Yes')
}
function Check-Cancel { if($script:cancel){throw [OperationCanceledException]::new('Операция остановлена пользователем.')} }
# Microsoft C runtime argument quoting: no cmd.exe interpolation for Git/uv/Python.
function Quote-Arg([string]$a) {
$q=[regex]::Replace($a,'(\\*)"','$1$1\"')
$q=[regex]::Replace($q,'(\\+)$','$1$1')
return '"'+$q+'"'
}
function Find-Exe([string]$name) {
$c=Get-Command "$name.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if($c){return $c.Source}
$paths=@()
if($name -eq 'uv'){$paths+= (Join-Path $env:USERPROFILE '.local\bin\uv.exe');$paths+=(Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\uv.exe')}
if($name -eq 'git'){$paths+=(Join-Path $env:ProgramFiles 'Git\cmd\git.exe');$paths+=(Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe')}
foreach($p in $paths){if(Test-Path -LiteralPath $p -PathType Leaf){return $p}}
if($name -eq 'uv'){throw 'uv не найден. Установите: winget install --id astral-sh.uv -e. Затем запустите утилиту заново.'}
if($name -eq 'git'){throw 'Git не найден. Установите: winget install --id Git.Git -e. Затем запустите утилиту заново.'}
throw "$name не найден."
}
function Run-External([string]$exe,[string[]]$argv,[string]$cwd,[switch]$Quiet,[switch]$AllowFailure,[hashtable]$ExtraEnvironment=@{}) {
Check-Cancel
$pi=New-Object Diagnostics.ProcessStartInfo
$pi.FileName=$exe;$pi.Arguments=(($argv | ForEach-Object {Quote-Arg $_}) -join ' ')
$pi.WorkingDirectory=$cwd;$pi.UseShellExecute=$false;$pi.CreateNoWindow=$true
$pi.RedirectStandardOutput=$true;$pi.RedirectStandardError=$true;$pi.RedirectStandardInput=$true
$pi.StandardOutputEncoding=$utf8;$pi.StandardErrorEncoding=$utf8
# Prevent a different active venv, global uv settings or index override from selecting another environment.
foreach($k in @($pi.EnvironmentVariables.Keys)){
if($k -match '^(UV_|PIP_|PYTHONPATH$|PYTHONHOME$|VIRTUAL_ENV$|CONDA_PREFIX$|GIT_DIR$|GIT_WORK_TREE$|GIT_INDEX_FILE$|GIT_COMMON_DIR$|GIT_OBJECT_DIRECTORY$|GIT_ALTERNATE_OBJECT_DIRECTORIES$)'){ $pi.EnvironmentVariables.Remove($k) }
}
$pi.EnvironmentVariables['GIT_TERMINAL_PROMPT']='0'
$pi.EnvironmentVariables['GIT_PAGER']='cat'
$isGitNetwork=([IO.Path]::GetFileName($exe) -ieq 'git.exe') -and (($argv -contains 'clone') -or ($argv -contains 'fetch') -or ($argv -contains 'ls-remote'))
if($isGitNetwork){
# Per-process only: do not modify Git's global config or disable TLS verification.
$pi.EnvironmentVariables['GCM_INTERACTIVE']='false'
$pi.EnvironmentVariables['GIT_HTTP_LOW_SPEED_LIMIT']='1'
$pi.EnvironmentVariables['GIT_HTTP_LOW_SPEED_TIME']='120'
$pi.EnvironmentVariables['GIT_PROGRESS_DELAY']='0'
}
$pi.EnvironmentVariables['PYTHONIOENCODING']='utf-8'
$pi.EnvironmentVariables['PYTHONUTF8']='1'
$pi.EnvironmentVariables['NO_COLOR']='1'
foreach($key in $ExtraEnvironment.Keys){$pi.EnvironmentVariables[$key]=[string]$ExtraEnvironment[$key]}
if(-not $Quiet){Log ('> '+[IO.Path]::GetFileName($exe)+' '+$pi.Arguments)}
$p=New-Object Diagnostics.Process;$p.StartInfo=$pi
$out=New-Object 'System.Collections.Generic.List[string]'
$err=New-Object 'System.Collections.Generic.List[string]'
try {
if(-not $p.Start()){throw "Не удалось запустить $exe"}
$script:proc=$p
$p.StandardInput.Close()
$a=$p.StandardOutput.ReadLineAsync();$b=$p.StandardError.ReadLineAsync();$cancelAt=$null
$clock=[Diagnostics.Stopwatch]::StartNew();$lastOutput=0.0;$lastHeartbeat=0.0
$idleLimit=if($argv -contains 'ls-remote'){120}else{300}
while($null -ne $a -or $null -ne $b -or -not $p.HasExited){
# Bound each drain to keep the UI responsive even during verbose builds.
for($i=0;$i -lt 100 -and $null -ne $a -and $a.IsCompleted;$i++){
$line=$a.GetAwaiter().GetResult()
if($null -eq $line){$a=$null;break}
$lastOutput=$clock.Elapsed.TotalSeconds;$lastHeartbeat=$lastOutput
$out.Add($line);if(-not $Quiet){Log $line};$a=$p.StandardOutput.ReadLineAsync()
}
for($i=0;$i -lt 100 -and $null -ne $b -and $b.IsCompleted;$i++){
$line=$b.GetAwaiter().GetResult()
if($null -eq $line){$b=$null;break}
$lastOutput=$clock.Elapsed.TotalSeconds;$lastHeartbeat=$lastOutput
$err.Add($line);if(-not $Quiet){Log $line};$b=$p.StandardError.ReadLineAsync()
}
[Windows.Forms.Application]::DoEvents();[Threading.Thread]::Sleep(20)
$elapsed=$clock.Elapsed.TotalSeconds;$idle=$elapsed-$lastOutput
if(-not $script:cancel -and $isGitNetwork -and $idle -ge $idleLimit){
Log ("Git: нет вывода уже {0} сек. Останавливаю сетевую операцию; проверьте соединение, прокси или VPN." -f [int]$idle)
if(-not $p.HasExited){
try{
$kill=New-Object Diagnostics.ProcessStartInfo
$kill.FileName=Join-Path $env:SystemRoot 'System32\taskkill.exe'
$kill.Arguments='/PID '+$p.Id+' /T /F';$kill.UseShellExecute=$false;$kill.CreateNoWindow=$true
$kp=[Diagnostics.Process]::Start($kill);try{[void]$kp.WaitForExit(3000)}finally{$kp.Dispose()}
if(-not $p.HasExited){$p.Kill()}
if(-not $p.WaitForExit(5000)){throw 'Процесс всё ещё запущен.'}
}catch{throw ('Не удалось остановить Git после тайм-аута: '+$_.Exception.Message+'. Проверьте Диспетчер задач.')}
}
throw 'Git: истекло время ожидания вывода. Установка/обновление не продолжены.'
}
if(-not $script:cancel -and -not $Quiet -and ($elapsed-$lastHeartbeat) -ge 20){
Log ("{0}: ожидание, прошло {1} сек., без нового вывода {2} сек." -f [IO.Path]::GetFileName($exe),[int]$elapsed,[int]$idle)
$lastHeartbeat=$elapsed
}
if($script:cancel){if($null -eq $cancelAt){$cancelAt=[DateTime]::UtcNow};if(([DateTime]::UtcNow-$cancelAt).TotalSeconds -gt 5){if(-not $p.HasExited){throw "Не удалось остановить дочерний процесс. Проверьте Диспетчер задач."};break}}
}
$p.WaitForExit();$code=$p.ExitCode
Check-Cancel
if($code -ne 0 -and -not $AllowFailure){
if($Quiet){foreach($line in $err){Log $line};foreach($line in $out){Log $line}}
throw ('{0}: код завершения {1}' -f [IO.Path]::GetFileName($exe),$code)
}
return [pscustomobject]@{Code=$code;Out=$out.ToArray();Err=$err.ToArray()}
} finally { $script:proc=$null;$p.Dispose() }
}
function Stop-Current {
if(-not $script:busy){return}
$script:cancel=$true;$stop.Enabled=$false
Log 'Запрошена остановка. Уже выполненные изменения не отменяются автоматически.'
$p=$script:proc
if($null -ne $p){
try {
if(-not $p.HasExited){
$kill=New-Object Diagnostics.ProcessStartInfo
$kill.FileName=Join-Path $env:SystemRoot 'System32\taskkill.exe'
$kill.Arguments='/PID '+$p.Id+' /T /F';$kill.UseShellExecute=$false;$kill.CreateNoWindow=$true
$kp=[Diagnostics.Process]::Start($kill);$kp.WaitForExit(3000)|Out-Null;$kp.Dispose()
if(-not $p.HasExited){$p.Kill()}
}
} catch {Log ('Не удалось остановить процесс: '+$_.Exception.Message)}
}
}
function Resolve-Root([string]$p) {
if([string]::IsNullOrWhiteSpace($p)){return $null}
try {$p=[IO.Path]::GetFullPath($p.Trim().Trim('"'))}catch{return $null}
foreach($d in @($p,(Join-Path $p 'ComfyUI'))){
if((Test-Path -LiteralPath $d -PathType Container) -and -not ((Get-Item -LiteralPath $d -Force -ErrorAction SilentlyContinue).Attributes -band [IO.FileAttributes]::ReparsePoint) -and (Test-Path -LiteralPath (Join-Path $d 'main.py') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $d 'comfy') -PathType Container) -and (Test-Path -LiteralPath (Join-Path $d 'requirements.txt') -PathType Leaf)){return $d}
};return $null
}
function Add-Root([string]$p) {
$r=Resolve-Root $p
if($r){Register-Install $r 'ComfyUI'}
return $r
}
function Get-Root {
$r=Resolve-Root $rootBox.Text
if(-not $r){throw 'Выберите папку ComfyUI с main.py, comfy и requirements.txt.'}
return $r
}
function Refresh-Env {
$old=$pythonBox.Text;$pythonBox.Items.Clear();$r=Resolve-Root $rootBox.Text;if(-not $r){return}
foreach($e in @(Get-EnvironmentCandidates $r $true)){[void]$pythonBox.Items.Add($e.Python)}
$active=Get-ActiveEnvironment $r $true
if($active -and $pythonBox.Items.Contains($active.Python)){$pythonBox.SelectedItem=$active.Python}
elseif($pythonBox.Items.Contains($old)){$pythonBox.SelectedItem=$old}
elseif($pythonBox.Items.Count){$pythonBox.SelectedIndex=0}
}

function Get-Python([string]$r) {
$p=$pythonBox.Text;$e=Get-EnvironmentCandidates $r $true | Where-Object {$_.Python -ieq $p} | Select-Object -First 1
if(-not $e){throw 'Выберите подтверждённое окружение текущей сборки.'};return $e.Python
}

function Select-Folder([string]$title,[string]$start='',[switch]$Multiple) {
try{if(-not ('ShaDar.ModernFolderPicker' -as [type])){
Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
namespace ShaDar {
    [ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IShellItem {
        void BindToHandler(IntPtr pbc, ref Guid bhid, ref Guid riid, out IntPtr ppv);
        void GetParent(out IShellItem parent);
        void GetDisplayName(uint sigdnName, out IntPtr name);
        void GetAttributes(uint mask, out uint attributes);
        void Compare(IShellItem other, uint hint, out int order);
    }
    [ComImport, Guid("B63EA76D-1F85-456F-A19C-48159EFA858B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IShellItemArray {
        void BindToHandler(IntPtr pbc, ref Guid bhid, ref Guid riid, out IntPtr ppv);
        void GetPropertyStore(int flags, ref Guid riid, out IntPtr ppv);
        void GetPropertyDescriptionList(IntPtr key, ref Guid riid, out IntPtr ppv);
        void GetAttributes(uint flags, uint mask, out uint attributes);
        void GetCount(out uint count);
        void GetItemAt(uint index, out IShellItem item);
        void EnumItems(out IntPtr enumerator);
    }
    [ComImport, Guid("D57C7288-D4AD-4768-BE02-9D969532D960"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IFileOpenDialog {
        [PreserveSig] int Show(IntPtr parent);
        void SetFileTypes(uint count, IntPtr filters);
        void SetFileTypeIndex(uint index);
        void GetFileTypeIndex(out uint index);
        void Advise(IntPtr events, out uint cookie);
        void Unadvise(uint cookie);
        void SetOptions(uint options);
        void GetOptions(out uint options);
        void SetDefaultFolder(IShellItem item);
        void SetFolder(IShellItem item);
        void GetFolder(out IShellItem item);
        void GetCurrentSelection(out IShellItem item);
        void SetFileName([MarshalAs(UnmanagedType.LPWStr)] string name);
        void GetFileName(out IntPtr name);
        void SetTitle([MarshalAs(UnmanagedType.LPWStr)] string title);
        void SetOkButtonLabel([MarshalAs(UnmanagedType.LPWStr)] string text);
        void SetFileNameLabel([MarshalAs(UnmanagedType.LPWStr)] string text);
        void GetResult(out IShellItem item);
        void AddPlace(IShellItem item, uint alignment);
        void SetDefaultExtension([MarshalAs(UnmanagedType.LPWStr)] string extension);
        void Close(int hr);
        void SetClientGuid(ref Guid guid);
        void ClearClientData();
        void SetFilter(IntPtr filter);
        void GetResults(out IShellItemArray items);
        void GetSelectedItems(out IShellItemArray items);
    }
    public static class ModernFolderPicker {
        [DllImport("shell32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
        static extern int SHCreateItemFromParsingName([MarshalAs(UnmanagedType.LPWStr)] string path, IntPtr pbc, ref Guid iid, [MarshalAs(UnmanagedType.Interface)] out IShellItem item);
        public static string Pick(IntPtr owner, string title, string start) {
            string[] paths = PickMany(owner, title, start, false);
            return paths.Length == 0 ? null : paths[0];
        }
        public static string[] PickMany(IntPtr owner, string title, string start, bool multiple) {
            IFileOpenDialog dialog = null;
            IShellItem initial = null, result = null;
            IShellItemArray results = null;
            IntPtr path = IntPtr.Zero;
            try {
                dialog = (IFileOpenDialog)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("DC1C5A9C-E88A-4DDE-A5A1-60F82A20AEF7")));
                uint options;
                dialog.GetOptions(out options);
                options = (options | 0x20u | 0x40u | 0x800u | 0x8u) & ~0x200u;
                if (multiple) options |= 0x200u;
                dialog.SetOptions(options);
                dialog.SetTitle(title);
                dialog.SetOkButtonLabel(multiple ? "Выбрать папки" : "Выбрать папку");
                if (!String.IsNullOrEmpty(start) && Directory.Exists(start)) {
                    Guid iid = typeof(IShellItem).GUID;
                    if (SHCreateItemFromParsingName(start, IntPtr.Zero, ref iid, out initial) == 0) dialog.SetFolder(initial);
                }
                int hr = dialog.Show(owner);
                if (hr == unchecked((int)0x800704C7)) return new string[0];
                Marshal.ThrowExceptionForHR(hr);
                if (!multiple) {
                    dialog.GetResult(out result);
                    result.GetDisplayName(0x80058000u, out path);
                    return new string[] { Marshal.PtrToStringUni(path) };
                }
                dialog.GetResults(out results);
                uint count;
                results.GetCount(out count);
                var selected = new System.Collections.Generic.List<string>();
                for (uint i = 0; i < count; i++) {
                    IShellItem item = null;
                    IntPtr p = IntPtr.Zero;
                    try {
                        results.GetItemAt(i, out item);
                        item.GetDisplayName(0x80058000u, out p);
                        selected.Add(Marshal.PtrToStringUni(p));
                    } finally {
                        if (p != IntPtr.Zero) Marshal.FreeCoTaskMem(p);
                        if (item != null) Marshal.ReleaseComObject(item);
                    }
                }
                return selected.ToArray();
            } finally {
                if (path != IntPtr.Zero) Marshal.FreeCoTaskMem(path);
                if (result != null) Marshal.ReleaseComObject(result);
                if (results != null) Marshal.ReleaseComObject(results);
                if (initial != null) Marshal.ReleaseComObject(initial);
                if (dialog != null) Marshal.ReleaseComObject(dialog);
            }
        }
    }
}
'@
}
if($Multiple){return [ShaDar.ModernFolderPicker]::PickMany($form.Handle,$title,$start,$true)}
return [ShaDar.ModernFolderPicker]::Pick($form.Handle,$title,$start)}catch{
Log ('Современный диалог недоступен: '+$_.Exception.Message)
if($Multiple){return (Select-ModelFoldersFallback $title $start)}
$d=New-Object Windows.Forms.Form;$d.Text=$title;$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(720,135)
$l=New-Object Windows.Forms.Label;$l.Text='Введите или вставьте полный путь к существующей папке:';$l.Location=New-Object Drawing.Point(12,12);$l.Size=New-Object Drawing.Size(695,25);$d.Controls.Add($l)
$t=New-Object Windows.Forms.TextBox;$t.Location=New-Object Drawing.Point(12,40);$t.Size=New-Object Drawing.Size(695,28);$t.Text=$start;$d.Controls.Add($t)
$ok=New-Object Windows.Forms.Button;$ok.Text='Выбрать';$ok.Location=New-Object Drawing.Point(470,82);$ok.Size=New-Object Drawing.Size(115,32);$ok.DialogResult='OK';$d.Controls.Add($ok);$d.AcceptButton=$ok
$cancel=New-Object Windows.Forms.Button;$cancel.Text='Отмена';$cancel.Location=New-Object Drawing.Point(590,82);$cancel.Size=New-Object Drawing.Size(115,32);$cancel.DialogResult='Cancel';$d.Controls.Add($cancel);$d.CancelButton=$cancel
try{if($d.ShowDialog($form) -ne 'OK'){return $null};$p=$t.Text.Trim().Trim('"');if(-not [IO.Directory]::Exists($p)){throw 'Папка не существует.'};return [IO.Path]::GetFullPath($p)}finally{$d.Dispose()}
}
}
function Resolve-Forge([string]$p){
if([string]::IsNullOrWhiteSpace($p)){return $null}
try{$p=[IO.Path]::GetFullPath($p.Trim().Trim('"'))}catch{return $null}
foreach($d in @($p,(Join-Path $p 'webui'))){
if((Test-Path -LiteralPath $d -PathType Container) -and -not ((Get-Item -LiteralPath $d -Force -ErrorAction SilentlyContinue).Attributes -band [IO.FileAttributes]::ReparsePoint) -and (Test-Path -LiteralPath (Join-Path $d 'launch.py') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $d 'modules_forge') -PathType Container) -and (Test-Path -LiteralPath (Join-Path $d 'modules\launch_utils.py') -PathType Leaf)){return $d}
};return $null
}
function Get-ForgeKind([string]$r){
$meta=Join-Path $r '.git';$conf=Join-Path $meta 'config';$head=Join-Path $meta 'HEAD'
try{
if((Test-Path -LiteralPath $conf -PathType Leaf) -and (Test-Path -LiteralPath $head -PathType Leaf)){
$c=[IO.File]::ReadAllText($conf);$h=[IO.File]::ReadAllText($head).Trim()
if($c -match '(?i)Haoming02/sd-webui-forge-classic(?:\.git)?(?:\s|$)'){
if($h -eq 'ref: refs/heads/torch' -or $h -match '^ref: refs/heads/shadar-torch-[0-9a-f]{10}-[0-9a-f]{6}$'){return 'Forge Neo (torch)'}
if($h -eq 'ref: refs/heads/neo' -or $h -match '^ref: refs/heads/shadar-neo-[0-9a-f]{10}-[0-9a-f]{6}$'){return 'Forge Neo'};if($h -eq 'ref: refs/heads/classic' -or $h -match '^ref: refs/heads/shadar-classic-[0-9a-f]{10}-[0-9a-f]{6}$'){return 'Forge Classic'}
}
if($c -match '(?i)lllyasviel/stable-diffusion-webui-forge(?:\.git)?(?:\s|$)'){return 'Forge original'}
}
}catch{}
return 'Forge (не определён)'
}
function Save-Library {
if($script:loadingLibrary){return}
try{
$json=ConvertTo-Json -InputObject @($script:registry.Values | Sort-Object Path) -Depth 3
$tmp=$script:libraryPath+'.'+$PID+'.tmp';[IO.File]::WriteAllText($tmp,$json,$utf8)
if([IO.File]::Exists($script:libraryPath)){[IO.File]::Replace($tmp,$script:libraryPath,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$script:libraryPath)}
}catch{if($script:busy){$script:bad++};Log ('Не удалось сохранить список: '+$_.Exception.Message)}finally{if($tmp -and [IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Register-Install([string]$r,[string]$kind){
$box=if($kind -eq 'ComfyUI'){$rootBox}else{$forgePath}
if(-not $box.Items.Contains($r)){[void]$box.Items.Add($r)}
if(-not $script:registry.ContainsKey($r) -or $script:registry[$r].Kind -ne $kind){
$script:registry[$r]=[pscustomobject]@{Path=$r;Kind=$kind}
if(-not $script:loadingLibrary){Save-Library}
}
}
function Add-Detected([string]$p){
if(-not (Test-ManagedBuildPath $p)){return}
$r=Resolve-Root $p;if($r){Register-Install $r 'ComfyUI'}
$r=Resolve-Forge $p;if($r){Register-Install $r (Get-ForgeKind $r)}
}
function Test-ManagedBuildPath([string]$path){
return ($path -notmatch '(?i)[\\/]unsloth[\\/]studio[\\/]sandbox(?:[\\/]|$)')
}
function Get-ManagedBuildState($e){
if(-not $e -or -not $e.Path -or -not (Test-ManagedBuildPath ([string]$e.Path))){return 'Hidden'}
try{
$root=[IO.Path]::GetPathRoot([string]$e.Path)
$drive=New-Object IO.DriveInfo($root)
if(-not $drive.IsReady){return 'Offline'}
}catch{return 'Offline'}
try{
$item=Get-Item -LiteralPath $e.Path -Force -ErrorAction Stop
if(-not $item.PSIsContainer){return 'Missing'}
}catch [System.Management.Automation.ItemNotFoundException]{return 'Missing'}
catch{return 'Offline'}
try{
$r=if($e.Kind -eq 'ComfyUI'){Resolve-Root $e.Path}else{Resolve-Forge $e.Path}
if($r){return 'Ready'}
# Existing folder without recognizable core files is not a usable build.
return 'Incomplete'
}catch{return 'Offline'}
}
function Refresh-BuildRegistry {
$changed=$false
foreach($e in @($script:registry.Values)){
if(-not $e -or -not $e.Path){continue}
$state=Get-ManagedBuildState $e
$box=if($e.Kind -eq 'ComfyUI'){$rootBox}else{$forgePath}
if($state -ne 'Ready'){
if($box.Items.Contains($e.Path)){$box.Items.Remove($e.Path)}
if($box.Text -eq $e.Path){$box.Text=''}
}elseif(-not $box.Items.Contains($e.Path)){[void]$box.Items.Add($e.Path)}
if($state -in @('Missing','Hidden')){
[void]$script:registry.Remove([string]$e.Path)
$changed=$true
Log ('Убрана неактуальная запись: '+$e.Path)
}
}
if($changed -and -not $script:loadingLibrary){Save-Library}
}
function Get-VisibleBuilds {
foreach($e in @($script:registry.Values)){if((Get-ManagedBuildState $e) -eq 'Ready'){$e}}
}

function Refresh-Library {
Refresh-BuildRegistry
$libList.BeginUpdate();try{
$libList.Items.Clear()
foreach($e in @(Get-VisibleBuilds | Sort-Object Kind,Path)){
if($null -eq $e -or $e.Path -isnot [string] -or $e.Kind -isnot [string]){Log 'Некорректная запись пропущена при обновлении списка.';continue}
$item=New-Object Windows.Forms.ListViewItem([string]$e.Kind);$item.Tag=$e
[void]$item.SubItems.Add([string]$e.Path)
$state='Нет Python';if(-not (Test-Path -LiteralPath $e.Path -PathType Container)){$state='Недоступна'}else{
try{
$isComfy=([string]$e.Kind -eq 'ComfyUI')
if(@(Get-EnvironmentCandidates -r ([string]$e.Path) -isComfy $isComfy).Count){$state='Python найден'}
}catch{$state='Ошибка проверки';Log ('Проверка сборки '+[string]$e.Path+': '+$_.Exception.Message)}
};[void]$item.SubItems.Add($state);[void]$libList.Items.Add($item)
}
}finally{$libList.EndUpdate()}
}
function Find-Roots {
$queue=New-Object 'System.Collections.Generic.Queue[object]'
$seen=New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
foreach($drive in [IO.DriveInfo]::GetDrives()){
if($drive.DriveType -in @('Fixed','Removable') -and $drive.IsReady){$queue.Enqueue([pscustomobject]@{Path=$drive.RootDirectory.FullName;Depth=0})}
}
$n=0;$initial=$script:registry.Count;$oldLoading=$script:loadingLibrary;$script:loadingLibrary=$true
$excluded=@('Windows','Program Files','Program Files (x86)','ProgramData','System Volume Information','$Recycle.Bin','Recovery','AppData','.git','node_modules','venv','.venv','python_embeded','python_embedded','models','custom_nodes','extensions','extensions-builtin','repositories','output','input','site-packages','Cache','Temp')
try{while($queue.Count -gt 0){
Check-Cancel;$entry=$queue.Dequeue();$d=$entry.Path
if(-not (Test-ManagedBuildPath $d) -or -not $seen.Add($d)){continue};$n++
$old=$script:registry.Count;Add-Detected $d;if($script:registry.Count -gt $old){Log ('Найдена сборка в '+$d)}
foreach($child in (Get-ChildItem -LiteralPath $d -Directory -Force -ErrorAction SilentlyContinue)){
if(($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $excluded -contains $child.Name -or $child.Name -like 'venv-*' -or [IO.File]::Exists((Join-Path $child.FullName 'pyvenv.cfg'))){continue}
$queue.Enqueue([pscustomobject]@{Path=$child.FullName;Depth=$entry.Depth+1})
}
if($n%20 -eq 0){$status.Text="Поиск: $n папок, найдено $($script:registry.Count)";[Windows.Forms.Application]::DoEvents()}
}}finally{$script:loadingLibrary=$oldLoading;Save-Library;Refresh-Library}
Log "Поиск завершён: $n папок; новых сборок $($script:registry.Count-$initial). Системные, служебные папки и ссылки пропущены."
if(-not (Resolve-Root $rootBox.Text) -and $rootBox.Items.Count){$rootBox.SelectedIndex=0}
if(-not (Resolve-Forge $forgePath.Text) -and $forgePath.Items.Count){$forgePath.SelectedIndex=0}
$script:ok++
}
function Selected-Install {
if($libList.SelectedItems.Count -ne 1){throw 'Выберите сборку из списка.'};return $libList.SelectedItems[0].Tag
}
function Select-Install($e){
if($e.Kind -eq 'ComfyUI'){$rootBox.Text=$e.Path;Refresh-Env;Set-Page 'comfy'}else{$forgePath.Text=$e.Path;Set-ForgeDetected $e.Path;Set-Page 'forge'}
}
# Launcher preferences are per Forge root; editing and launching are independent.
function Get-ForgeLauncherChoices([string]$r){
 $result=@{EditShaDar=$false;RunShaDar=$false}
 $f=Join-Path (Get-MaintenanceDir $r) 'forge-launcher-choice.json'
 if([IO.File]::Exists($f)){
  try{
   Assert-PlainPath $f
   $o=ConvertFrom-Json ([IO.File]::ReadAllText($f))
   foreach($key in @('EditShaDar','RunShaDar')){
    $prop=$o.PSObject.Properties[$key]
    if($prop -and $prop.Value -is [bool]){$result[$key]=$prop.Value}
   }
  }catch{Log ('Не удалось прочитать выбор BAT Forge: '+$_.Exception.Message)}
 }
 return $result
}
function Get-SelectedForgeLauncher([string]$r,[bool]$edit){
 $choice=Get-ForgeLauncherChoices $r
 $useShaDar=if($edit){$choice.EditShaDar}else{$choice.RunShaDar}
 $name=if($useShaDar){'Start-ShaDar-Forge.bat'}else{'webui-user.bat'}
 return (Join-Path $r $name)
}
function Sync-ForgeLauncherChoices([string]$r){
 if($script:forgeChoiceRoot -ieq $r){return}
 $script:syncForgeChoice=$true
 try{
  $choice=Get-ForgeLauncherChoices $r
  $forgeEditShaDar.Checked=$choice.EditShaDar
  $forgeRunShaDar.Checked=$choice.RunShaDar
  $script:forgeChoiceRoot=$r
 }finally{$script:syncForgeChoice=$false}
}
function Save-ForgeLauncherChoice([string]$key,[bool]$value){
 if($script:syncForgeChoice){return}
 $r=Resolve-Forge $forgePath.Text
 if(-not $r){$script:forgeChoiceRoot='';$script:syncForgeChoice=$true;try{$forgeEditShaDar.Checked=$false;$forgeRunShaDar.Checked=$false}finally{$script:syncForgeChoice=$false};Log 'Сначала выберите существующую сборку Forge.';return}
 try{
  $choice=Get-ForgeLauncherChoices $r
  $choice[$key]=$value
  Write-MaintenanceText (Join-Path (Get-MaintenanceDir $r) 'forge-launcher-choice.json') (ConvertTo-Json -InputObject $choice -Compress)
  $script:forgeChoiceRoot='';Sync-ForgeLauncherChoices $r
  Log ('Forge BAT: '+$r+' | редактор: '+$(if($choice.EditShaDar){'ShaDar'}else{'родной'})+' | запуск: '+$(if($choice.RunShaDar){'ShaDar'}else{'родной'}))
 }catch{
  Log ('Не удалось сохранить выбор BAT: '+$_.Exception.Message)
  $script:forgeChoiceRoot='';Sync-ForgeLauncherChoices $r
 }
}
function Set-ForgeDetected([string]$r){
Sync-ForgeLauncherChoices $r
if($script:forgeProxyRoot -ine $r){
 $script:forgeProxyRoot=$r
 $bat=Join-Path $r 'Start-ShaDar-Forge.bat'
 try{$forgeNoProxy.Checked=Test-LauncherLocalProxy $bat}catch{Log ('NO_PROXY: '+$_.Exception.Message);$forgeNoProxy.Checked=$true}
 $forgeFlags.Text='';$forgePort.Value=7860
 if([IO.File]::Exists($bat)){
  try{$a=Read-LauncherArguments $bat $false $true;$forgeFlags.Text=$a.Extra;$forgePort.Value=$a.Port}
  catch{Log ('Аргументы существующего BAT не прочитаны: '+$_.Exception.Message)}
 }
}
switch(Get-ForgeKind $r){'Forge Neo'{$forgeType.SelectedIndex=0};'Forge Classic'{$forgeType.SelectedIndex=1};'Forge original'{$forgeType.SelectedIndex=2};'Forge Neo (torch)'{$forgeType.SelectedIndex=3};default{Log 'Ветка Forge не определена. Для новой установки выберите вариант отдельно.'}}
}
# Normalize JSON arrays returned by Windows PowerShell 5.1, including nested legacy lists.
function Import-LibraryRecord($record){
if($null -eq $record){return}
if($record -is [array]){foreach($child in $record){Import-LibraryRecord $child};return}
if($record.Path -isnot [string] -or $record.Kind -isnot [string] -or [string]::IsNullOrWhiteSpace($record.Path) -or [string]::IsNullOrWhiteSpace($record.Kind)){Log 'Пропущена некорректная запись списка сборок.';return}
$path=[string]$record.Path;$kind=[string]$record.Kind
if($kind -notin @('ComfyUI','Forge Neo','Forge Classic','Forge original','Forge Neo (torch)','Forge (не определён)')){Log ('Неизвестный тип сборки: '+$kind);return}
try{$path=[IO.Path]::GetFullPath($path)}catch{Log ('Некорректный путь сборки: '+$path);return}
$script:registry[$path]=[pscustomobject]@{Path=$path;Kind=$kind}
try{Add-Detected $path}catch{Log ('Не удалось проверить сохранённую сборку '+$path+': '+$_.Exception.Message)}
}
function Load-Library {
if(Test-Path -LiteralPath $script:libraryPath -PathType Leaf){
try{
$records=ConvertFrom-Json ([IO.File]::ReadAllText($script:libraryPath))
Import-LibraryRecord $records
}catch{Log ('Не удалось прочитать список сборок: '+$_.Exception.Message)}
}
}
function Assert-PlainPath([string]$p){
$current=[IO.Path]::GetFullPath($p)
while($current){
if(Test-Path -LiteralPath $current){if((Get-Item -LiteralPath $current -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Путь проходит через ссылку: $current"}}
$parent=[IO.Path]::GetDirectoryName($current);if(-not $parent -or $parent -eq $current){break};$current=$parent
}
}
function Get-ModelMap([string]$kind){
if($kind -eq 'ComfyUI'){return [ordered]@{'Checkpoints'='models\checkpoints';'LoRA'='models\loras';'VAE'='models\vae';'Text Encoders'='models\text_encoders';'ControlNet'='models\controlnet';'Upscalers'='models\upscale_models';'Embeddings'='models\embeddings';'Diffusion Models'='models\diffusion_models'}}
return [ordered]@{'Checkpoints'='models\Stable-diffusion';'LoRA'='models\Lora';'VAE'='models\VAE';'Text Encoders'='models\text_encoder';'ControlNet'='models\ControlNet';'ESRGAN'='models\ESRGAN';'Embeddings'='embeddings'}
}
function Get-ModelRoot($e){
$r=if($e.Kind -eq 'ComfyUI'){Resolve-Root $e.Path}else{Resolve-Forge $e.Path}
if(-not $r){throw 'Выбранная сборка недоступна.'}
Assert-PlainPath $r
return $r
}
function Get-PhysicalFolder([string]$path){
if(-not ('ShaDar.PhysicalFolder' -as [type])){
Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Text;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
namespace ShaDar {
 public static class PhysicalFolder {
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
  static extern SafeFileHandle CreateFile(string name, uint access, uint share, IntPtr security, uint disposition, uint flags, IntPtr template);
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
  static extern uint GetFinalPathNameByHandle(SafeFileHandle h, StringBuilder name, uint length, uint flags);
  public static string Resolve(string path) {
   using (SafeFileHandle h=CreateFile(path,0,7,IntPtr.Zero,3,0x02000000,IntPtr.Zero)) {
    if(h.IsInvalid) throw new Win32Exception(Marshal.GetLastWin32Error());
    StringBuilder s=new StringBuilder(32768);
    uint n=GetFinalPathNameByHandle(h,s,(uint)s.Capacity,0);
    if(n==0) throw new Win32Exception(Marshal.GetLastWin32Error());
    if(n>=s.Capacity) throw new IOException("Path too long");
    string result=s.ToString();
    if(result.StartsWith(@"\\?\UNC\",StringComparison.OrdinalIgnoreCase)) throw new IOException("Network targets are not supported");
    if(result.StartsWith(@"\\?\")) result=result.Substring(4);
    return result;
   }
  }
 }
}
'@
}
if(-not [IO.Directory]::Exists($path)){throw "Папка недоступна: $path"}
$p=[ShaDar.PhysicalFolder]::Resolve($path).TrimEnd('\')
if($p -notmatch '^[A-Za-z]:\\.+' -or $p -match '[\[\]]'){throw "Поддерживаются только локальные папки без квадратных скобок: $p"}
Assert-PlainPath $p
return $p
}
function Test-LinkOverlap([string]$a,[string]$b){
return ($a -ieq $b -or $a.StartsWith($b+'\',[StringComparison]::OrdinalIgnoreCase) -or $b.StartsWith($a+'\',[StringComparison]::OrdinalIgnoreCase))
}
function Add-ModelChildLink([string]$dest,[string]$source){
$dest=[IO.Path]::GetFullPath($dest).TrimEnd('\');$source=Get-PhysicalFolder $source
if($dest -match '[\[\]]' -or $dest -notmatch '^[A-Za-z]:\\.+'){throw "Недопустимый путь: $dest"}
if(Test-LinkOverlap $dest $source){throw 'Источник и назначение пересекаются.'}
$parent=Split-Path -Parent $dest
Assert-PlainPath $parent
[void][IO.Directory]::CreateDirectory($parent)
Assert-PlainPath $parent
$physicalParent=Get-PhysicalFolder $parent
if(Test-LinkOverlap (Join-Path $physicalParent (Split-Path -Leaf $dest)) $source){throw 'Физические пути источника и назначения пересекаются.'}
# Enumerate parent entries so even a dangling reparse point is treated as occupied.
$leaf=Split-Path -Leaf $dest
$entry=Get-ChildItem -LiteralPath $parent -Force -ErrorAction Stop | Where-Object {$_.Name -ieq $leaf} | Select-Object -First 1
if($entry){
if($entry.PSIsContainer -and $entry.LinkType -in @('Junction','SymbolicLink')){
$current=$null;try{$current=Get-PhysicalFolder $entry.FullName}catch{}
if($current -ieq $source){Log "Уже существует: $dest -> $source";$script:skip++;return}
}
Log "Пропущено: путь уже занят: $dest";$script:skip++;return
}
[void](New-Item -ItemType Junction -Path $dest -Target $source -ErrorAction Stop)
Log "Junction: $dest -> $source";$script:ok++
}
function Select-ModelFoldersFallback([string]$title,[string]$start){
$parent=Select-Folder 'Выберите родительскую папку, содержащую нужные каталоги' $start
if(-not $parent){return}
$folders=@(Get-ChildItem -LiteralPath $parent -Directory -Force -ErrorAction Stop | Sort-Object Name)
if(-not $folders.Count){Log 'В выбранной папке нет вложенных каталогов.';return}
$d=New-Object Windows.Forms.Form;$d.Text=$title;$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(800,500);$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$hint=New-Object Windows.Forms.Label;$hint.Text="Отметьте нужные папки: $parent";$hint.SetBounds(12,10,776,45);$d.Controls.Add($hint)
$list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(12,60,776,380);$list.Anchor='Top,Bottom,Left,Right';$list.CheckOnClick=$true;$list.HorizontalScrollbar=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
foreach($folder in $folders){[void]$list.Items.Add($folder.Name,$false)}
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одной';$all.SetBounds(12,452,170,35);$all.Anchor='Bottom,Left';$d.Controls.Add($all)
$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$yes=New-Object Windows.Forms.Button;$yes.Text='Выбрать';$yes.SetBounds(530,452,125,35);$yes.Anchor='Bottom,Right';$yes.DialogResult='OK';$d.AcceptButton=$yes;$d.Controls.Add($yes)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(665,452,123,35);$no.Anchor='Bottom,Right';$no.DialogResult='Cancel';$d.CancelButton=$no;$d.Controls.Add($no)
try{if($d.ShowDialog($form) -ne 'OK'){return};foreach($i in $list.CheckedIndices){$folders[$i].FullName}}finally{$d.Dispose()}
}
function Link-Models($e){
$r=Get-ModelRoot $e;$map=Get-ModelMap $e.Kind
$d=New-Object Windows.Forms.Form;$d.Text='Создать ссылки внутри папки моделей';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(550,155)
$l=New-Object Windows.Forms.Label;$l.Text='Категория моделей (сама папка не заменяется):';$l.SetBounds(12,10,525,24);$d.Controls.Add($l)
$c=New-Object Windows.Forms.ComboBox;$c.SetBounds(12,38,525,30);$c.DropDownStyle='DropDownList';[void]$c.Items.AddRange([object[]]@($map.Keys));$c.SelectedIndex=0;$d.Controls.Add($c)
$b=New-Object Windows.Forms.Button;$b.Text='Выбрать исходные папки (Ctrl / Shift)';$b.SetBounds(12,85,525,35);$b.DialogResult='OK';$d.AcceptButton=$b;$d.Controls.Add($b)
try{if($d.ShowDialog($form) -ne 'OK'){return};$relative=$map[[string]$c.SelectedItem]}finally{$d.Dispose()}
$base=Join-Path $r $relative
try{Assert-PlainPath $base}catch{throw "Категория уже является ссылкой или находится внутри ссылки. Сначала восстановите обычную папку: $base. Ничего не изменено."}
$picked=@(Select-Folder 'Выберите одну или несколько папок моделей (Ctrl / Shift)' (Split-Path -Parent $r) -Multiple | Where-Object {$_})
if(-not $picked.Count){return}
$entries=@();$seen=@{}
foreach($p in $picked){
Check-Cancel
try{
$name=Split-Path -Leaf ($p.TrimEnd('\'));if(-not $name){throw 'Выберите папку, а не корень диска.'}
$source=Get-PhysicalFolder $p;$dest=Join-Path $base $name
if($seen.ContainsKey($dest)){Log "Пропущено: одинаковое имя назначения: $dest";$script:skip++;continue}
$seen[$dest]=$true
$entries+= [pscustomobject]@{Dest=$dest;Target=$source}
}catch{Log "Ошибка подготовки ссылки: $p : $($_.Exception.Message)";$script:bad++}
}
if(-not $entries.Count){return}
$d=New-Object Windows.Forms.Form;$d.Text='Подтвердите создание ссылок';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(940,460);$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$hint=New-Object Windows.Forms.Label;$hint.Text="Назначение: $base`nЗакройте сборку. Существующие файлы и папки не заменяются.";$hint.SetBounds(12,8,916,55);$d.Controls.Add($hint)
$list=New-Object Windows.Forms.ListView;$list.SetBounds(12,68,916,330);$list.Anchor='Top,Bottom,Left,Right';$list.View='Details';$list.FullRowSelect=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$list.CheckBoxes=$true;$d.Controls.Add($list)
[void]$list.Columns.Add('Имя ссылки',220);[void]$list.Columns.Add('Исходная папка',675)
foreach($entry in $entries){$item=New-Object Windows.Forms.ListViewItem((Split-Path -Leaf $entry.Dest));[void]$item.SubItems.Add($entry.Target);$item.Checked=$true;[void]$list.Items.Add($item)}
$yes=New-Object Windows.Forms.Button;$yes.Text='Создать ссылки';$yes.SetBounds(620,412,160,35);$yes.Anchor='Bottom,Right';$yes.DialogResult='OK';$d.AcceptButton=$yes;$d.Controls.Add($yes)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(790,412,138,35);$no.Anchor='Bottom,Right';$no.DialogResult='Cancel';$d.CancelButton=$no;$d.Controls.Add($no)
try{if($d.ShowDialog($form) -ne 'OK'){return};$chosen=@(foreach($i in $list.CheckedIndices){$entries[$i]})}finally{$d.Dispose()}
if(-not $chosen.Count){return}
foreach($entry in $chosen){
Check-Cancel;[Windows.Forms.Application]::DoEvents();Check-Cancel
try{Add-ModelChildLink $entry.Dest $entry.Target}catch{Log "Ошибка: $($entry.Dest) : $($_.Exception.Message)";$script:bad++}
}
}
function Choose-LinkSource($dest,[switch]$Settings,[switch]$Core){
Refresh-BuildRegistry
$choices=@(Get-VisibleBuilds | Where-Object {$_.Path -ine $dest.Path -and (-not ($Settings -or $Core) -or (($_.Kind -eq 'ComfyUI') -eq ($dest.Kind -eq 'ComfyUI')))} | Sort-Object Kind,Path)
$d=New-Object Windows.Forms.Form;$d.Text=if($Core){'Из какого Forge перенести настройки ядра?'}elseif($Settings){'Из какой сборки перенести расширения / ноды?'}else{'Из какой сборки взять ссылки?'};$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(850,160)
$l=New-Object Windows.Forms.Label;$l.Text='Выберите установленную сборку-источник:';$l.SetBounds(12,12,825,25);$d.Controls.Add($l)
$c=New-Object Windows.Forms.ComboBox;$c.SetBounds(12,40,825,30);$c.DropDownStyle='DropDownList';$c.DropDownWidth=825
foreach($e in $choices){[void]$c.Items.Add("$($e.Kind) | $($e.Path)")};[void]$c.Items.Add('Другая папка...');$c.SelectedIndex=0;$d.Controls.Add($c)
$b=New-Object Windows.Forms.Button;$b.Text='Продолжить';$b.SetBounds(607,92,230,35);$b.DialogResult='OK';$d.AcceptButton=$b;$d.Controls.Add($b)
try{if($d.ShowDialog($form) -ne 'OK'){return};$index=$c.SelectedIndex}finally{$d.Dispose()}
if($index -lt $choices.Count){return $choices[$index]}
$p=Select-Folder 'Выберите установленный ComfyUI или Forge';if(-not $p){return}
if(-not $Core){$r=Resolve-Root $p;if($r){return [pscustomobject]@{Path=$r;Kind='ComfyUI'}}}
$r=Resolve-Forge $p;if($r){return [pscustomobject]@{Path=$r;Kind=(Get-ForgeKind $r)}}
throw 'Поддерживаемая сборка не найдена.'
}
function Get-ImportedLinks($source,$dest){
$src=Get-ModelRoot $source;$dst=Get-ModelRoot $dest
if($src -ieq $dst){throw 'Источник и назначение — одна сборка.'}
$from=Get-ModelMap $source.Kind;$to=Get-ModelMap $dest.Kind
# Same program family: retain even custom model categories, with identical relative paths.
$sameFamily=(($source.Kind -eq 'ComfyUI') -eq ($dest.Kind -eq 'ComfyUI'))
if($sameFamily){
$from=[ordered]@{};$to=[ordered]@{}
$models=Join-Path $src 'models'
if(Test-Path -LiteralPath $models -PathType Container){
Assert-PlainPath $models
foreach($category in (Get-ChildItem -LiteralPath $models -Directory -Force -ErrorAction Stop)){
if($category.Name -like '*.shadar-backup-*'){continue}
$relative='models\'+$category.Name
$from[$category.Name]=$relative;$to[$category.Name]=$relative
}
}
if($source.Kind -ne 'ComfyUI'){$from['@embeddings']='embeddings';$to['@embeddings']='embeddings'}
}
foreach($key in $from.Keys){
Check-Cancel
if(-not $to.Contains($key)){continue}
$base=Join-Path $src $from[$key];$out=Join-Path $dst $to[$key]
if(-not (Test-Path -LiteralPath $base -PathType Container)){continue}
try{Assert-PlainPath $base;Assert-PlainPath $out}catch{Log "Пропущена категория ${key}: $($_.Exception.Message)";$script:skip++;continue}
$queue=New-Object 'System.Collections.Generic.Queue[string]';$queue.Enqueue($base)
while($queue.Count){
Check-Cancel;[Windows.Forms.Application]::DoEvents();Check-Cancel;$dir=$queue.Dequeue()
try{Assert-PlainPath $dir;$items=@(Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction Stop)}catch{Log "Не удалось прочитать $dir : $($_.Exception.Message)";$script:skip++;continue}
foreach($item in $items){
if($item.Name -like '*.shadar-backup-*'){continue}
if($item.Attributes -band [IO.FileAttributes]::ReparsePoint){
if($item.LinkType -notin @('Junction','SymbolicLink')){Log "Неизвестный тип ссылки: $($item.FullName)";$script:skip++;continue}
try{
$target=Get-PhysicalFolder $item.FullName
$rel=$item.FullName.Substring($base.Length).TrimStart('\')
$path=Join-Path $out $rel
if(Test-LinkOverlap $path $target){throw 'Источник и назначение пересекаются.'}
[pscustomobject]@{Label="$key\$rel  ->  $target";Dest=$path;Target=$target}
}catch{Log "Пропущена ссылка $($item.FullName): $($_.Exception.Message)";$script:skip++}
}else{$queue.Enqueue($item.FullName)}
}
}
}
}
function Import-ModelLinks($dest){
$source=Choose-LinkSource $dest;if(-not $source){return}
Log "Импорт ссылок: $($source.Path) -> $($dest.Path)"
$entries=@(Get-ImportedLinks $source $dest)
if(-not $entries.Count){Log 'Подходящие ссылки на папки моделей не найдены.';return}
$d=New-Object Windows.Forms.Form;$d.Text='Выберите ссылки для импорта';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(1000,550);$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$hint=New-Object Windows.Forms.Label;$hint.Text="Назначение: $($dest.Path)`nФайлы не копируются. Существующие пути не заменяются.";$hint.SetBounds(12,8,976,54);$d.Controls.Add($hint)
$list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(12,65,976,420);$list.Anchor='Top,Bottom,Left,Right';$list.CheckOnClick=$true;$list.HorizontalScrollbar=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
foreach($entry in $entries){[void]$list.Items.Add($entry.Label,$true)}
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одной';$all.SetBounds(12,500,165,35);$all.Anchor='Bottom,Left';$d.Controls.Add($all)
$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$yes=New-Object Windows.Forms.Button;$yes.Text='Импортировать';$yes.SetBounds(695,500,145,35);$yes.Anchor='Bottom,Right';$yes.DialogResult='OK';$d.AcceptButton=$yes;$d.Controls.Add($yes)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(850,500,138,35);$no.Anchor='Bottom,Right';$no.DialogResult='Cancel';$d.CancelButton=$no;$d.Controls.Add($no)
try{if($d.ShowDialog($form) -ne 'OK'){return};$chosen=@(foreach($i in $list.CheckedIndices){$entries[$i]})}finally{$d.Dispose()}
if(-not $chosen.Count){return}
if(-not (Ask "Закройте целевую сборку. Создать выбранные ссылки ($($chosen.Count))? Существующие папки не будут заменены.")){return}
foreach($entry in $chosen){
Check-Cancel;[Windows.Forms.Application]::DoEvents();Check-Cancel
try{Add-ModelChildLink $entry.Dest $entry.Target}catch{Log "Ошибка: $($entry.Dest) : $($_.Exception.Message)";$script:bad++}
}
}
function Get-Packages([string]$py,[string]$r) {
$code=@'
import importlib.metadata as m, json, re
out={}
for d in m.distributions():
    n=d.metadata.get('Name')
    if not n: continue
    k=re.sub(r'[-_.]+','-',n).lower()
    if k in out and out[k]!=d.version: raise RuntimeError('Conflicting versions of '+k)
    out[k]=d.version
print(json.dumps(out,ensure_ascii=True))
'@
$res=Run-External $py @('-I','-c',$code) $r -Quiet
$obj=($res.Out -join "`n") | ConvertFrom-Json
$map=@{};foreach($p in $obj.PSObject.Properties){$map[$p.Name]=[string]$p.Value};return $map
}
function Protected-Snapshot($map){
$out=@{};foreach($n in $script:protected){if($map.ContainsKey($n)){$out[$n]=$map[$n]}};return $out
}
function Assert-Plan($res,$pins){
foreach($line in @($res.Out)+@($res.Err)){
if($line -match '^\s*[-+~]\s+([A-Za-z0-9_.-]+)(?=[\s=<>!@\[]|$)'){
$name=($Matches[1] -replace '[-_.]+','-').ToLowerInvariant()
if($pins.ContainsKey($name)){throw "Защита окружения: uv планирует изменить $name. Установка отменена до внесения изменений."}
}
}
}
function Choose-PackageManager {
$choice=Show-MaintChoice 'Менеджер зависимостей' 'Выберите способ установки пакетов. uv также используется для создания venv и проверки каталога PyTorch.' @('uv','pip') $false 'uv'
if(-not $choice){return $false}
$script:packageManager=$choice
Log ('Менеджер зависимостей: '+$choice)
return $true
}
function Ensure-LocalPip([string]$r,[string]$py){
$probe=Run-External $py @('-m','pip','--version') $r -Quiet -AllowFailure
if($probe.Code -ne 0){
[void](Run-External $py @('-m','ensurepip','--upgrade') $r)
[void](Run-External $py @('-m','pip','--version') $r)
}
}
function Run-Pip([string]$r,[string]$py,[string[]]$arguments,[switch]$AllowFailure){
return (Run-External $py (@('-m','pip','--disable-pip-version-check','--no-input')+@($arguments)) $r -AllowFailure:$AllowFailure -ExtraEnvironment @{PIP_CONFIG_FILE='NUL'})
}
function Install-PipProtected([string]$r,[string]$py,[string[]]$requirements,[switch]$Upgrade,[switch]$NoIsolation,[switch]$AllowSource,[switch]$AllowFailure){
Ensure-LocalPip $r $py
$before=Get-Packages $py $r;$pins=Protected-Snapshot $before
if(-not $before.ContainsKey('torch')){throw 'Сначала установите PyTorch.'}
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('shadar-pip-'+[Guid]::NewGuid().ToString('N')+'.txt')
$report=$tmp+'.json'
try{
$lines=@(foreach($n in ($pins.Keys|Sort-Object)){
if($pins[$n] -notmatch '^[A-Za-z0-9.+!_-]+$'){throw "Необычная версия $n."}
"$n===$($pins[$n])"
})
[IO.File]::WriteAllLines($tmp,[string[]]$lines,$utf8)
$args2=@('install','--index-url','https://pypi.org/simple','--constraint',$tmp,'--progress-bar','off')+@($requirements)
if($Upgrade){$args2+='--upgrade'}
if($NoIsolation){$args2+='--no-build-isolation'}
$binary=if($AllowSource -or $builds.Checked){'torch,torchvision,torchaudio'}else{':all:'}
$planArgs=$args2+@('--only-binary',$binary,'--dry-run','--report',$report)
$plan=Run-Pip $r $py $planArgs -AllowFailure
if($plan.Code -ne 0 -and $binary -eq ':all:' -and -not $AllowFailure){
if(Ask 'pip не смог подобрать зависимости только из wheel. Разрешить сборку из исходников для этой операции? PyTorch останется закреплённым и бинарным.'){
$binary='torch,torchvision,torchaudio'
$plan=Run-Pip $r $py ($args2+@('--only-binary',$binary,'--dry-run','--report',$report)) -AllowFailure
}
}
if($plan.Code -ne 0){if($AllowFailure){return $false};throw 'pip: не удалось разрешить зависимости; установка не начата.'}
$json=ConvertFrom-Json ([IO.File]::ReadAllText($report))
foreach($item in @($json.install)){
if($item -and $item.metadata){$n=([string]$item.metadata.name -replace '[-_.]+','-').ToLowerInvariant();if($pins.ContainsKey($n)){throw "Защита: pip планирует заменить $n."}}
}
Check-Cancel
$res=Run-Pip $r $py ($args2+@('--only-binary',$binary)) -AllowFailure
$after=Get-Packages $py $r
foreach($n in $pins.Keys){if(-not $after.ContainsKey($n) -or $after[$n] -cne $pins[$n]){$script:unsafeChange=$true;throw "ВНИМАНИЕ: версия $n изменилась."}}
if($res.Code -ne 0){if($AllowFailure){return $false};$script:unsafeChange=$true;throw 'pip: установка не завершилась; проверьте журнал.'}
Log 'Версии PyTorch сохранены.'
return $true
}finally{Remove-Item -LiteralPath $tmp,$report -Force -ErrorAction SilentlyContinue}
}
function Install-SelectedTorch([string]$r,[string]$py,[string]$index,[string]$pre,[string[]]$pins,[string[]]$uvArgs){
if($script:packageManager -eq 'pip'){
Ensure-LocalPip $r $py
$args2=@('install','--index-url',$index,'--only-binary',':all:','--progress-bar','off')+@($pins)
if($pre -eq 'allow'){$args2+='--pre'}
[void](Run-Pip $r $py ($args2+@('--dry-run')))
[void](Run-Pip $r $py $args2)
}else{
$uv=Find-Exe 'uv'
[void](Run-External $uv ($uvArgs+@('--dry-run')) $r)
[void](Run-External $uv $uvArgs $r)
}
}
function Install-Requirements([string]$r,[string]$py,[string]$req,[switch]$Upgrade) {
Check-Cancel
if(-not (Test-Path -LiteralPath $req -PathType Leaf)){Log "Нет requirements.txt: $req";return}
if($script:packageManager -eq 'pip'){
[void](Install-PipProtected (Split-Path -Parent $req) $py @('--requirement',$req) -Upgrade:$Upgrade)
return
}
$uv=Find-Exe 'uv'
$before=Get-Packages $py $r;$pins=Protected-Snapshot $before
if(-not $before.ContainsKey('torch')){throw 'В этом окружении отсутствует torch. Не устанавливаю зависимости автоматически; сначала установите совместимый PyTorch.'}
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('shadar-constraints-'+[Guid]::NewGuid().ToString('N')+'.txt')
try{
$lines=@(foreach($n in ($pins.Keys|Sort-Object)){
if($pins[$n] -notmatch '^[A-Za-z0-9.+!_-]+$'){throw "Необычная версия $n; установка отменена."}
"$n===$($pins[$n])"
})
[IO.File]::WriteAllLines($tmp,[string[]]$lines,$utf8)
Log ('Защищены: '+($lines -join ', '))
$args2=@('--no-config','pip','install','--python',$py,'--constraint',$tmp,'--requirements',$req,'--no-progress','--color','never')
if($Upgrade){$args2+='--upgrade'}
if(-not $builds.Checked){$args2+='--no-build'}
$cwd=Split-Path -Parent $req
$plan=Run-External $uv ($args2+@('--dry-run')) $cwd -AllowFailure
if($plan.Code -ne 0 -and -not $builds.Checked -and ((@($plan.Out)+@($plan.Err)) -join "`n") -match '(?i)building from source is disabled|no usable wheels|no-build|source distributions are disabled'){
if(-not (Ask "Для $req не удалось подобрать готовые wheel. Разрешить сборку зависимостей из исходников только для этой операции? Сборка может выполнять код пакетов. Защищённые пакеты останутся закреплены и только бинарными.")){throw 'Сборка из исходников не разрешена; зависимости не изменены.'}
$args2=@($args2 | Where-Object {$_ -ne '--no-build'})
foreach($n in $script:protected){$args2+=@('--only-binary',$n)}
$plan=Run-External $uv ($args2+@('--dry-run')) $cwd -AllowFailure
}
if($plan.Code -ne 0){throw 'Не удалось разрешить зависимости; установка не начата.'}
Assert-Plan $plan $pins
Check-Cancel
try {
[void](Run-External $uv $args2 $cwd)
$after=Get-Packages $py $r
} catch {
$script:unsafeChange=$true
Log "Установка была начата, но не подтверждена. Проверьте окружение."
throw
}
foreach($n in $pins.Keys){if(-not $after.ContainsKey($n) -or $after[$n] -cne $pins[$n]){$script:unsafeChange=$true;throw "ВНИМАНИЕ: версия $n изменилась! Прекратите обновление."}}
Log 'Версии PyTorch (torch, torchvision, torchaudio) сохранены.'
} finally {Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}
}
function Assert-GitRoot([string]$git,[string]$r) {
$res=Run-External $git @('-C',$r,'rev-parse','--show-toplevel') $r -Quiet
$top=([string]($res.Out -join '')).Replace('/','\').TrimEnd('\')
if($top -ine ([IO.Path]::GetFullPath($r).TrimEnd('\'))){throw "Это не самостоятельный Git-репозиторий: $r"}
}
function Find-ImportUpstream([string]$git,[string]$r,[string]$preferred='') {
$refs=Run-External $git @('-C',$r,'for-each-ref','--contains','HEAD','--format=%(refname:short)','refs/remotes/origin') $r -Quiet
$candidates=@($refs.Out | ForEach-Object {$_.Trim()} | Where-Object {$_ -like 'origin/*' -and $_ -ne 'origin/HEAD'} | Sort-Object -Unique)
if($preferred -and $candidates -contains $preferred){return $preferred}
if($candidates.Count -eq 1){if($preferred -and $preferred -ne $candidates[0] -and -not (Ask "Ветка источника $preferred не найдена. Привязать $r к $($candidates[0])?")){return $null};return [string]$candidates[0]}
if($candidates.Count -gt 1){return (Show-MaintChoice 'Ветка обновления расширения' "Несколько удалённых веток содержат текущий коммит:`n$r. Выберите правильную ветку; при отмене ничего не изменится." $candidates)}
Log ('Нет удалённой ветки origin, содержащей текущий коммит: '+$r+'. Привязка не выполнена.')
return $null
}
function Set-ImportUpstream([string]$git,[string]$r,[string]$preferred='') {
$up=Find-ImportUpstream $git $r $preferred
if(-not $up){return $false}
[void](Run-External $git @('-C',$r,'branch',('--set-upstream-to='+$up)) $r)
Log ('Ветка обновления: '+$up)
return $true
}
function Update-Git([string]$r) {
$git=Find-Exe 'git';Assert-GitRoot $git $r
$isManagedCore=((Resolve-Root $r) -ieq $r -or (Resolve-Forge $r) -ieq $r)
if($isManagedCore){$gs=Get-CoreState $git $r;if($gs.Branch -match '^shadar-(neo|classic|original|comfy)-'){Log 'Версия закреплена. Для обновления выберите последнюю версию в управлении сборкой.';return $false}}
$status2=Run-External $git @('-C',$r,'status','--porcelain','--untracked-files=no') $r -Quiet
if(@($status2.Out).Count -gt 0){
Log ('Есть локальные изменения в '+$r+'. Git проверит, можно ли обновить без их перезаписи.')
foreach($line in $status2.Out){Log $line}
}
$branch=((Run-External $git @('-C',$r,'symbolic-ref','--quiet','--short','HEAD') $r).Out -join '').Trim()
$up=Run-External $git @('-C',$r,'rev-parse','--abbrev-ref','--symbolic-full-name','@{upstream}') $r -Quiet -AllowFailure
if($up.Code -ne 0){
if($isManagedCore -or $branch -notmatch '^shadar-import-[a-f0-9]{12}$'){throw 'Не настроена удалённая ветка обновления. Выберите upstream вручную.'}
Log 'Восстановление привязки импортированного расширения.'
[void](Run-External $git @('-C',$r,'fetch','--progress','origin') $r)
if(-not (Set-ImportUpstream $git $r)){return $false}
}else{[void](Run-External $git @('-C',$r,'fetch','--progress') $r)}
$counts=Run-External $git @('-C',$r,'rev-list','--left-right','--count','HEAD...@{upstream}') $r -Quiet
$pair=([string]($counts.Out -join '')).Trim() -split '\s+'
if($pair.Count -ne 2 -or $pair[0] -notmatch '^\d+$' -or $pair[1] -notmatch '^\d+$'){throw 'Не удалось определить состояние ветки Git.'}
$ahead=[long]$pair[0];$behind=[long]$pair[1]
Log ("Коммиты: локальных +$ahead; входящих +$behind")
if($ahead -gt 0 -and $behind -gt 0){
Log 'Ветки разошлись. Пропущено: требуется ручное объединение в GitHub Desktop. Локальные коммиты не удалены.'
return $false
}
if($behind -eq 0){
if($ahead -gt 0){Log 'Входящих обновлений нет. Локальные коммиты сохранены.'}
else{Log 'Репозиторий уже актуален.'}
return $true
}
if($isManagedCore){Save-VersionPoint $git $r 'Перед обновлением ядра'}
$merge=Run-External $git @('-C',$r,'-c','submodule.recurse=false','merge','--ff-only','--no-autostash','--no-overwrite-ignore','@{upstream}') $r -AllowFailure
if($merge.Code -ne 0){
throw 'Git отказался обновлять репозиторий. Проверьте сообщение Git выше: возможен конфликт локальных файлов или другая ошибка. Принудительный сброс и stash не выполнялись; зависимости этой сборки не обновлялись.'
}
Log 'Обновление Git выполнено без принудительного сброса.'
return $true
}
function Get-Nodes([string]$r) {
$dir=Join-Path $r 'custom_nodes';if(-not (Test-Path -LiteralPath $dir -PathType Container)){return}
foreach($d in (Get-ChildItem -LiteralPath $dir -Directory -ErrorAction Stop)){
if($d.Name.StartsWith('.') -or $d.Name -eq '__pycache__' -or ($d.Attributes -band [IO.FileAttributes]::ReparsePoint)){continue}
$d.FullName
}
}
function Choose-Nodes([string[]]$nodes,[string]$title,[bool]$includeCore=$false) {
$dialog=New-Object Windows.Forms.Form;$dialog.Text=$title;$dialog.StartPosition='CenterParent';$dialog.ClientSize=New-Object Drawing.Size(620,450);$dialog.BackColor=$bg;$dialog.ForeColor=$fg;$dialog.Font=$form.Font
$list=New-Object Windows.Forms.CheckedListBox;$list.Location=New-Object Drawing.Point(12,12);$list.Size=New-Object Drawing.Size(596,370);$list.Anchor='Top,Bottom,Left,Right';$list.CheckOnClick=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$dialog.Controls.Add($list)
$paths=@();if($includeCore){$paths+='@CORE@';[void]$list.Items.Add('[ComfyUI] requirements.txt',$true)}
foreach($n in $nodes){$paths+=$n;[void]$list.Items.Add((Split-Path -Leaf $n),$true)}
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одной';$all.Location=New-Object Drawing.Point(12,399);$all.Size=New-Object Drawing.Size(150,35);$all.Anchor='Bottom,Left';$dialog.Controls.Add($all)
$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$yes=New-Object Windows.Forms.Button;$yes.Text='Продолжить';$yes.Location=New-Object Drawing.Point(330,399);$yes.Size=New-Object Drawing.Size(135,35);$yes.DialogResult='OK';$yes.Anchor='Bottom,Right';$dialog.Controls.Add($yes)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.Location=New-Object Drawing.Point(473,399);$no.Size=New-Object Drawing.Size(135,35);$no.DialogResult='Cancel';$no.Anchor='Bottom,Right';$dialog.Controls.Add($no);$dialog.AcceptButton=$yes;$dialog.CancelButton=$no
try {if($dialog.ShowDialog($form) -eq 'OK'){foreach($i in $list.CheckedIndices){$paths[$i]}}}finally{$dialog.Dispose()}
}
function Input-Url {
$d=New-Object Windows.Forms.Form;$d.Text='Установка кастомной ноды';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(670,140);$d.FormBorderStyle='FixedDialog';$d.MaximizeBox=$false;$d.MinimizeBox=$false
$l=New-Object Windows.Forms.Label;$l.Text='HTTPS-ссылка на репозиторий GitHub (owner/repo):';$l.SetBounds(14,12,640,24);$d.Controls.Add($l)
$t=New-Object Windows.Forms.TextBox;$t.SetBounds(14,40,640,28);$d.Controls.Add($t)
$ok=New-Object Windows.Forms.Button;$ok.Text='Установить';$ok.SetBounds(424,90,110,32);$ok.DialogResult='OK';$d.Controls.Add($ok);$d.AcceptButton=$ok
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(544,90,110,32);$no.DialogResult='Cancel';$d.Controls.Add($no);$d.CancelButton=$no
try{if($d.ShowDialog($form) -eq 'OK'){return $t.Text.Trim()};return $null}finally{$d.Dispose()}
}
# Launch argument editor. Read argparse declarations as AST, never import the application.
function Get-ArgumentCatalog([string]$r,[string]$py,[bool]$isComfy){
$code=@'
import ast, json, pathlib, re, sys, tokenize
root=pathlib.Path(sys.argv[1]); kind=sys.argv[2]
files=['comfy/cli_args.py'] if kind=='comfy' else ['modules/cmd_args.py','modules/shared_cmd_options.py','modules/paths_internal.py','modules_forge/forge_parser.py','modules_forge/args.py','backend/args.py','backend/cli_args.py','modules/launch_utils.py','launch.py']
# Include additional CLI/parser modules without following linked directories.
if kind!='comfy':
    for folder in ('modules','modules_forge','backend'):
        d=root/folder
        if d.is_dir() and not d.is_symlink():
            for p in d.glob('*.py'):
                if re.search(r'(?:cli|cmd|arg|parser)',p.stem,re.I): files.append(p.relative_to(root).as_posix())
                elif p.is_file() and not p.is_symlink() and p.stat().st_size <= 4*1024*1024:
                    try:
                        if b'--disable-preset' in p.read_bytes() or b'--sort-preset' in p.read_bytes():
                            files.append(p.relative_to(root).as_posix())
                    except OSError:
                        pass
    # Forge registers built-in and external extension arguments via preload.py.
    # Inspect declarations statically, without importing or executing extensions.
    # A disabled external extension need not expose its options; this scanner
    # limits discovery to built-in preloads for core Forge flags.
    d=root/'extensions-builtin'
    if d.is_dir() and not d.is_symlink() and not getattr(d.stat(),'st_file_attributes',0)&0x400:
        for ext in sorted(d.iterdir()):
            if not ext.is_dir() or ext.is_symlink() or getattr(ext.stat(),'st_file_attributes',0)&0x400:
                continue
            p=ext/'preload.py'
            if p.is_file() and not p.is_symlink():
                files.append(p.relative_to(root).as_posix())

def val(node,default=None):
    try: return ast.literal_eval(node)
    except (ValueError,TypeError,SyntaxError,RecursionError): return default

def name(node):
    if isinstance(node,ast.Name): return node.id
    if isinstance(node,ast.Attribute): return name(node.value)+'.'+node.attr
    return ''

rows={}; sources=[]; errors=[]
for rel in dict.fromkeys(files):
    p=root/rel
    if not p.is_file(): continue
    try:
        if p.stat().st_size>4*1024*1024: raise ValueError('file too large')
        with tokenize.open(p) as f: tree=ast.parse(f.read(),filename=rel)
    except (OSError,SyntaxError,UnicodeError,ValueError) as e:
        errors.append(rel+': '+str(e)); continue
    groups={}
    for n in ast.walk(tree):
        if isinstance(n,(ast.Assign,ast.AnnAssign)) and isinstance(n.value,ast.Call) and isinstance(n.value.func,ast.Attribute) and n.value.func.attr=='add_mutually_exclusive_group':
            for t in (n.targets if isinstance(n,ast.Assign) else [n.target]):
                k=name(t)
                if k: groups[k]=rel+':'+k
    for n in ast.walk(tree):
        if not isinstance(n,ast.Call) or not isinstance(n.func,ast.Attribute) or n.func.attr!='add_argument': continue
        flags=[val(x) for x in n.args]; flags=[x for x in flags if isinstance(x,str) and re.fullmatch(r'--?[A-Za-z0-9][A-Za-z0-9_-]*',x)]
        long=[x for x in flags if x.startswith('--')]
        if not long: continue
        flag=long[0]; kw={k.arg:k.value for k in n.keywords if k.arg}
        action=val(kw.get('action'),'store'); action=action if isinstance(action,str) else 'store'
        nargs=val(kw.get('nargs'),None)
        boolean=action in ('store_true','store_false','store_const','append_const','count','help','version') or name(kw.get('action')).endswith('BooleanOptionalAction')
        arity='0' if boolean else str(nargs if nargs is not None else 1)
        choices=val(kw.get('choices'),[]); choices=[str(c) for c in choices] if isinstance(choices,(tuple,list,set)) else []
        h=val(kw.get('help'),''); h=h if isinstance(h,str) else ''
        if flag not in rows:
            rows[flag]={'flag':flag,'aliases':flags,'help':h,'arity':arity,'group':groups.get(name(n.func.value),''),'choices':choices,'source':rel,'action':action}
        elif not rows[flag]['help'] and h: rows[flag]['help']=h
    sources.append(rel)
# Forge preset architectures can be declared in either a legacy Python Enum
# or the new builtin.json. Parse both statically; never import Forge modules.
if kind == 'forge' and '--disable-preset' in rows:
    row = rows['--disable-preset']
    preset_names = {}
    preset_source = ''
    try:
        path = root / 'presets' / 'builtin.json'
        if path.is_file() and path.stat().st_size <= 4*1024*1024:
            presets = json.loads(path.read_text(encoding='utf-8-sig'))
            if isinstance(presets, list):
                preset_names = {p['arch']: p['name'] for p in presets
                                if isinstance(p, dict) and isinstance(p.get('arch'), str)
                                and re.fullmatch(r'[A-Za-z0-9_-]+',p['arch'])
                                and isinstance(p.get('name'),str)}
                if preset_names:
                    preset_source = 'presets/builtin.json'
    except (OSError,ValueError,TypeError,KeyError) as e:
        errors.append('presets/builtin.json: '+str(e))
    # Legacy Neo 2.33.1: class PresetArch(Enum), with numeric members.
    # Restrict extraction to the enum's own top-level members.
    if not preset_names:
        rel = 'modules_forge/presets.py'
        path = root / rel
        try:
            if path.is_file() and path.stat().st_size <= 4*1024*1024:
                with tokenize.open(path) as f:
                    source = f.read()
                tree = ast.parse(source, filename=rel)
                source_lines = source.splitlines()
                for cls in tree.body:
                    if not isinstance(cls, ast.ClassDef) or cls.name != 'PresetArch':
                        continue
                    if not any(name(b).split('.')[-1] in ('Enum','IntEnum','StrEnum') for b in cls.bases):
                        continue
                    for member in cls.body:
                        if isinstance(member, ast.Assign):
                            targets, value = member.targets, member.value
                        elif isinstance(member, ast.AnnAssign):
                            targets, value = [member.target], member.value
                        else:
                            continue
                        constant = val(value)
                        is_auto = isinstance(value, ast.Call) and name(value.func).split('.')[-1] == 'auto'
                        if not (type(constant) in (str,int) or is_auto):
                            continue
                        for target in targets:
                            if not isinstance(target, ast.Name) or target.id.startswith('_'):
                                continue
                            key = target.id
                            if not re.fullmatch(r'[A-Za-z0-9_-]+',key):
                                continue
                            # Legacy members have human-readable comments (e.g. xl = 2 # SDXL).
                            # They are labels only; actual CLI values are enum member names.
                            label = key
                            line = source_lines[member.lineno-1]
                            if '#' in line:
                                label = line.split('#',1)[1].strip() or key
                            preset_names[key] = label
                    if preset_names:
                        preset_source = rel + ':PresetArch'
                    break
        except (OSError,ValueError,SyntaxError,UnicodeError) as e:
            errors.append(rel+': '+str(e))
    if not row['choices'] and preset_names:
        row['choices'] = list(preset_names)
    if preset_names:
        row['preset_names'] = preset_names
        row['preset_source'] = preset_source
    elif row['choices']:
        row['preset_source'] = row['source'] + ':choices'
print(json.dumps({'rows':sorted(rows.values(),key=lambda x:x['flag']),'sources':sources,'errors':errors},ensure_ascii=True))
'@
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('shadar-args-'+[Guid]::NewGuid().ToString('N')+'.py')
try{
[IO.File]::WriteAllText($tmp,$code,$utf8)
$mode=if($isComfy){'comfy'}else{'forge'}
$res=Run-External $py @('-I','-S',$tmp,$r,$mode) $r -Quiet
$data=ConvertFrom-Json ($res.Out -join "`n")
if(-not @($data.rows | Where-Object {$_}).Count){throw 'В исходниках не найдено объявлений аргументов. BAT не изменён.'}
Log ('Аргументы обнаружены: '+@($data.rows).Count+'; файлы: '+($data.sources -join ', '))
foreach($errLine in @($data.errors | Where-Object {$_})){Log ('Частичный анализ: '+$errLine)}
return $data
}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Get-ArgumentCategory([string]$flag){
if($flag -in @('--disable-preset','--sort-preset')){return 'Основные'}
if($flag -in @('--sage','--flash','--uv','--uv-symlink','--uv-local-cache')){return 'Установка'}
switch -Regex ($flag){
'attention|xformers|sage|flash|triton|fp8|fp16|bf16|fp32|fast|kitchen|cuda-malloc|cuda-stream|cudnn|tf32|non-blocking|precision' {return 'Ускорение'}
'vram|ram|memory|offload|gpu-only|cpu|cache|device|reserve|pin-' {return 'Память / устройство'}
'install|upgrade|reinstall|uv|requirements|skip-prepare|manager' {return 'Установка'}
'debug|verbose|log|test|disable.*(?:extension|node)|safe|skip-version' {return 'Диагностика'}
'port|listen|launch|browser|api|server|share|host|cors|auth' {return 'Основные'}
default {return 'Прочие'}
}
}
function Get-ArgumentDescription([string]$flag){
$map=@{
'--cuda-malloc'='Асинхронный распределитель памяти CUDA';'--disable-cuda-malloc'='Отключить асинхронный распределитель CUDA';'--cuda-stream'='Использовать отдельный поток CUDA для операций с весами';'--pin-shared-memory'='Закрепить системную память';'--pynvml'='Использовать NVML для сведений о видеопамяти';
'--use-pytorch-cross-attention'='Attention PyTorch';'--use-sage-attention'='SageAttention';'--use-flash-attention'='FlashAttention';'--use-ck-attention'='Comfy Kitchen Attention';'--use-split-cross-attention'='Разделённый Attention';'--use-quad-cross-attention'='Quad Attention';'--disable-xformers'='Отключить xFormers';'--xformers'='Включить xFormers (если поддерживается)';
'--enable-triton-backend'='Разрешить backend Triton';'--fast-fp8'='Ускоренные вычисления FP8';'--fast-fp16'='Ускоренные вычисления FP16';'--fast'='Включить экспериментальные оптимизации';'--force-fp16'='Принудительно FP16';'--force-fp32'='Принудительно FP32';'--fp16-vae'='VAE в FP16';'--bf16-vae'='VAE в BF16';'--fp32-vae'='VAE в FP32';
'--lowvram'='Режим экономии видеопамяти';'--novram'='Минимизация использования VRAM';'--normalvram'='Обычный режим VRAM';'--highvram'='Удерживать больше весов в VRAM';'--gpu-only'='Размещать модели на GPU';'--reserve-vram'='Зарезервировать видеопамять (ГБ)';'--disable-dynamic-vram'='Отключить динамическое управление VRAM';'--enable-dynamic-vram'='Включить динамическое управление VRAM';'--disable-smart-memory'='Отключить умное управление памятью';'--cpu-vae'='Выполнять VAE на CPU';'--cuda-device'='Выбрать устройство CUDA по номеру';'--cache-none'='Не кэшировать результаты нод';'--cache-lru'='Размер кэша LRU';'--cache-classic'='Классическое кэширование';
'--api'='Включить API Forge';'--disable-all-custom-nodes'='Не загружать кастомные ноды';'--disable-all-extensions'='Не загружать расширения';'--disable-extra-extensions'='Не загружать дополнительные расширения';'--verbose'='Уровень подробности журнала';'--uv'='Использовать uv вместо pip для установки зависимостей Forge';'--uv-local-cache'='Хранить кэш uv локально';'--uv-symlink'='Режим ссылок uv';'--sage'='Установка SageAttention через штатный launcher';'--flash'='Установка FlashAttention через штатный launcher';'--skip-install'='Пропустить установку зависимостей при запуске';'--skip-torch-cuda-test'='Пропустить проверку CUDA (не исправляет проблему)';'--enable-manager'='Встроенный Manager (не нужен для классического Manager)';'--preview-method'='Метод предварительного просмотра';'--disable-preset'='Скрыть архитектуры в списке и редакторе пресетов';'--sort-preset'='Сортировать пресеты по имени'
}
if($map.ContainsKey($flag)){return $map[$flag]};return ''
}
function Get-ArgumentManaged([bool]$isComfy){
if($isComfy){return @('--port','--listen','--auto-launch','--disable-auto-launch','--cpu')}
return @('--port','--autolaunch','--share','--server-name')
}
function Split-ArgumentText([string]$text){
$text=$text.Trim()
if(-not $text){return}
# Match the existing BAT generator's intentionally restricted grammar.
if($text -notmatch '^[A-Za-z0-9_.,:/=+ -]+$' -or $text -notmatch '^--[A-Za-z]'){throw 'Поддерживаются простые флаги и значения без кавычек, путей с пробелами и специальных символов CMD.'}
$current=$null
foreach($tok in ($text -split ' +')){
if($tok -match '^(--[A-Za-z][A-Za-z0-9_-]*)(?:=(.*))?$'){
if($current){$current}
$current=[pscustomobject]@{Flag=$Matches[1];Values=@();Inline=$false}
if($Matches.ContainsKey(2)){$current.Values=@($Matches[2]);$current.Inline=$true}
}elseif($current){$current.Values+= $tok}else{throw ('Не удалось разобрать аргумент: '+$tok)}
}
if($current){$current}
}
function Join-ArgumentText($entries){
return ((@($entries | Where-Object {$_} | ForEach-Object {if($_.Inline -and $_.Values.Count -eq 1){$_.Flag+'='+$_.Values[0]}else{(@($_.Flag)+@($_.Values)) -join ' '}})) -join ' ')
}
# Read the manager's local bypass and the conventional explicit BAT settings.
function Test-LauncherLocalProxy([string]$file){
 if(-not [IO.File]::Exists($file)){return $true}
 foreach($line in [IO.File]::ReadAllLines($file)){
  if($line -match '(?i)^\s*(?:@)?(?:if defined NO_PROXY \(set|set)\s+"?NO_PROXY=' -and $line -match '(?i)(?:=|,)\s*(?:localhost|127\.0\.0\.1|::1)(?=,|"|\s|$)'){return $true}
 }
 return $false
}
function Get-NativeForgeArgumentLine([string]$file){
 if(-not [IO.File]::Exists($file)){throw "Родной BAT не найден: $file. Выберите BAT ShaDar или восстановите родной файл."}
 Assert-PlainPath $file
 $bytes=[IO.File]::ReadAllBytes($file)
 if([Array]::IndexOf($bytes,[byte]0) -ge 0){throw 'Нестандартная кодировка родного BAT. Файл не изменён.'}
 # ISO-8859-1 maps each byte to a single character, preserving all other lines,
 # including comments in OEM/ANSI/UTF-8 and the original CRLF/LF.
 $encoding=[Text.Encoding]::GetEncoding(28591)
 $raw=$encoding.GetString($bytes)
 $pattern='(?im)^(?<prefix>[ \t]*@?set[ \t]+)(?:"COMMANDLINE_ARGS=(?<quoted>[^"\r\n]*)"[ \t]*|COMMANDLINE_ARGS=(?<plain>[^\r\n]*))(?=\r?$)'
 $matchesFound=[regex]::Matches($raw,$pattern)
 if($matchesFound.Count -ne 1 -or [regex]::Matches(($raw -replace '(?im)^[ \t]*@?(?:rem(?:[ \t]|$)|::)[^\r\n]*',''),'(?i)\bCOMMANDLINE_ARGS[ \t]*=').Count -ne 1){
  throw 'В родном BAT нет одной однозначной строки set COMMANDLINE_ARGS. Файл не изменён; отредактируйте его вручную.'
 }
 $m=$matchesFound[0];$g=if($m.Groups['quoted'].Success){$m.Groups['quoted']}else{$m.Groups['plain']}
 # Validate static literal arguments. Variables, quotes within values and CMD operators
 # are not rewritten by the structured editor.
 [void](Split-ArgumentText $g.Value)
 return [pscustomobject]@{Bytes=$bytes;Raw=$raw;Encoding=$encoding;Value=$g.Value;Index=$g.Index;Length=$g.Length}
}
function Read-NativeForgeArguments([string]$file){
 $line=Get-NativeForgeArgumentLine $file
 $result=@{Port=7860;HasPort=$false;Browser=$false;Cpu=$false;Extra='';NoProxy=(Test-LauncherLocalProxy $file);NativeLine=$line}
 $extra=@()
 foreach($entry in @(Split-ArgumentText $line.Value)){
  if($entry.Flag -eq '--port'){
   $n=0
   if($result.HasPort -or $entry.Values.Count -ne 1 -or -not [int]::TryParse([string]$entry.Values[0],[ref]$n) -or $n -lt 1 -or $n -gt 65535){throw 'Некорректный или повторный порт в родном BAT.'}
   $result.Port=$n;$result.HasPort=$true
  }else{$extra+=$entry}
 }
 $result.Extra=Join-ArgumentText $extra
 return $result
}
# Change only explicit localhost bypass settings in the native BAT.
function Update-NativeForgeProxy([string]$raw,[bool]$enabled){
 $localPattern='^(?:localhost|127\.0\.0\.1|::1)$'
 $simplePattern='(?i)^(?<prefix>[ \t]*@?set[ \t]+)(?:"NO_PROXY=(?<quoted>[^"\r\n]*)"[ \t]*|NO_PROXY=(?<plain>[^\r\n]*))$'
 $managedPattern='(?i)^[ \t]*@?if defined NO_PROXY \(set "NO_PROXY=(?:localhost,127\.0\.0\.1,::1|127\.0\.0\.1,localhost,::1),%NO_PROXY%"\) else set "NO_PROXY=(?:localhost,127\.0\.0\.1,::1|127\.0\.0\.1,localhost,::1)"[ \t]*$'
 $parts=[regex]::Split($raw,'(?<=\n)')
 $out=New-Object 'System.Collections.Generic.List[string]'
 foreach($part in $parts){
  $body=$part -replace '\r?\n$',''
  if($body -match '(?i)^[ \t]*@?(?:rem(?:[ \t]|$)|::)' -or $body -notmatch '(?i)\bNO_PROXY[ \t]*='){
   $out.Add($part);continue
  }
  if($body -match $managedPattern){if($enabled){$out.Add($part)};continue}
  $m=[regex]::Match($body,$simplePattern)
  if(-not $m.Success){throw 'Нестандартная команда NO_PROXY в родном BAT. Измените её вручную; файл не изменён.'}
  $g=if($m.Groups['quoted'].Success){$m.Groups['quoted']}else{$m.Groups['plain']}
  if($m.Groups['plain'].Success -and $g.Value -match '[&|<>^]'){throw 'Сложная строка NO_PROXY. Файл не изменён.'}
  if($enabled){$out.Add($part);continue}
  $values=@($g.Value.Split(',') | Where-Object {$_.Trim() -notmatch $localPattern})
  $value=$values -join ','
  $out.Add($part.Substring(0,$g.Index)+$value+$part.Substring($g.Index+$g.Length))
 }
 $updated=$out -join ''
 if($enabled){
  # Use the normal native launch call, after the user's own environment settings.
  $calls=[regex]::Matches($updated,'(?im)^[ \t]*@?call[ \t]+(?:"(?:%~dp0)?webui\.bat"|(?:%~dp0)?webui\.bat)[ \t]*(?=\r?$)')
  if($calls.Count -ne 1){throw 'Не найдена однозначная строка call webui.bat. NO_PROXY не изменён; отредактируйте BAT вручную.'}
  $nl=if($updated.Contains([string][char]13+[char]10)){[string][char]13+[char]10}else{[string][char]10}
  $line='if defined NO_PROXY (set "NO_PROXY=localhost,127.0.0.1,::1,%NO_PROXY%") else set "NO_PROXY=localhost,127.0.0.1,::1"'
  $updated=$updated.Insert($calls[0].Index,$line+$nl)
 }
 return $updated
}
function Write-NativeForgeArguments([string]$file,$original,[string]$arguments,[bool]$noProxy){
 [void](Split-ArgumentText $arguments)
 $current=Get-NativeForgeArgumentLine $file
 if([Convert]::ToBase64String($current.Bytes) -cne [Convert]::ToBase64String($original.Bytes)){
  throw 'Родной BAT был изменён после открытия редактора. Откройте редактор повторно.'
 }
 $updated=$current.Raw.Substring(0,$current.Index)+$arguments+$current.Raw.Substring($current.Index+$current.Length)
 $proxyChanged=(Test-LauncherLocalProxy $file) -ne $noProxy
 if($proxyChanged){$updated=Update-NativeForgeProxy $updated $noProxy}
 if($current.Raw -ceq $updated){Log "Аргументы и NO_PROXY не изменились: $file";return $true}
 Write-SettingsBytes $file ($current.Encoding.GetBytes($updated))
 Log "Обновлён родной BAT (COMMANDLINE_ARGS / NO_PROXY): $file"
 return $true
}
function Read-LauncherArguments([string]$file,[bool]$isComfy,[bool]$useUv){
$result=@{Port=7860;Browser=$false;Cpu=$false;Extra='';UvExplicit=(-not $isComfy);NoProxy=(Test-LauncherLocalProxy $file)};if($isComfy){$result.Port=8188}
if(-not (Test-Path -LiteralPath $file -PathType Leaf)){if(-not $isComfy -and $useUv){$result.Extra='--uv'};return $result}
$raw=$null
foreach($line in [IO.File]::ReadAllLines($file)){
if($line -match '(?i)^\s*(?:@)?set\s+"COMMANDLINE_ARGS=(.*)"\s*$'){$raw=$Matches[1]}
elseif($line -match '(?i)^\s*(?:@)?set\s+COMMANDLINE_ARGS=(.*)$'){$raw=$Matches[1]}
elseif($line -match '(?i)^\s*(?:@)?(?:"[^"\r\n]*python(?:\.exe)?"|[^\s"&|<>]*python(?:\.exe)?)\s+(?:-s\s+)?(?:[^\s"&|<>]*[\\/])?(?:main|launch)\.py(?:\s+(.*))?\s*$'){if($Matches.ContainsKey(1) -and $Matches[1] -match '%COMMANDLINE_ARGS%' -and $null -ne $raw){continue};$raw=if($Matches.ContainsKey(1)){$Matches[1]}else{''}}
}
if($null -eq $raw){throw 'Не удалось однозначно прочитать аргументы этого BAT. Файл не изменён.'}
$extra=@()
foreach($a in @(Split-ArgumentText $raw)){
$flag=$a.Flag;$v=@($a.Values)
if($flag -eq '--port'){
$n=0;if($v.Count -ne 1 -or -not [int]::TryParse([string]$v[0],[ref]$n) -or $n -lt 1 -or $n -gt 65535){throw 'Некорректный порт в BAT.'};$result.Port=$n;continue
}
if($isComfy){
if($flag -eq '--listen'){if($v.Count -ne 1 -or $v[0] -ne '127.0.0.1'){throw 'Этот BAT включает сетевой доступ. Импорт не изменяет сетевую настройку автоматически.'};continue}
if($flag -eq '--auto-launch'){$result.Browser=$true;continue}
if($flag -eq '--disable-auto-launch'){$result.Browser=$false;continue}
if($flag -eq '--cpu'){$result.Cpu=$true;continue}
}else{
if($flag -eq '--autolaunch'){$result.Browser=$true;continue}
if($flag -in @('--uv','--uv-symlink','--uv-local-cache') -and -not $useUv){throw ('В импортируемом BAT есть '+$flag+', не предусмотренный выбранной веткой.')}
if($flag -in @('--share','--server-name')){throw 'Импорт публичных / нестандартных сетевых настроек не поддерживается.'}
}
$extra+= $a
}
$result.Extra=Join-ArgumentText $extra;return $result
}
function Assert-ForgePresetSelection($entries,$catalog){
$selected=@($entries | Where-Object {$_.Flag -eq '--disable-preset'})
if(-not $selected.Count){return}
$row=$catalog.rows | Where-Object {$_.flag -eq '--disable-preset'} | Select-Object -First 1
if(-not $row){throw 'Эта версия Forge не поддерживает --disable-preset.'}
if($selected.Count -ne 1){throw 'Укажите --disable-preset один раз.'}
$a=$selected[0];$values=@($a.Values);$choices=@($row.choices | Where-Object {$_})
if(-not $values.Count){throw 'Укажите хотя бы один скрываемый пресет или уберите --disable-preset.'}
if($a.Inline -and $values.Count -gt 1){throw 'Для нескольких пресетов используйте --disable-preset sd lumina wan (через пробел).'}
$seen=@{}
foreach($v in $values){
 if($v -match ','){throw 'Пресеты перечисляются через пробел: --disable-preset sd lumina wan.'}
 if($v -notmatch '^[A-Za-z0-9_-]+$'){throw ('Недопустимый идентификатор пресета: '+$v)}
 if($choices.Count -and $choices -cnotcontains $v){throw ('Неизвестный пресет: '+$v)}
 if($seen.ContainsKey($v)){throw ('Повтор пресета: '+$v)};$seen[$v]=$true
}
if($choices.Count -and $values.Count -ge $choices.Count){throw 'Оставьте хотя бы один доступный пресет Forge.'}
}
function Show-ForgePresetPicker($owner,$row,[string[]]$initial){
$choices=@($row.choices | Where-Object {$_})
if(-not $choices.Count){throw 'Не удалось прочитать список архитектур из этой сборки.'}
$w=New-Object Windows.Forms.Form;$w.Text='Forge — скрыть пресеты';$w.StartPosition='CenterParent';$w.ClientSize=New-Object Drawing.Size(490,510);$w.FormBorderStyle='FixedDialog';$w.MaximizeBox=$false;$w.MinimizeBox=$false;$w.BackColor=$bg;$w.ForeColor=$fg;$w.Font=$form.Font;$w.AutoScaleMode='Dpi'
$hint=New-Object Windows.Forms.Label;$hint.SetBounds(14,12,460,44);$hint.Text='Отметьте пресеты, которые нужно скрыть. Модели и их настройки не удаляются.';$w.Controls.Add($hint)
$checks=New-Object Windows.Forms.CheckedListBox;$checks.SetBounds(14,64,462,328);$checks.CheckOnClick=$true;$checks.IntegralHeight=$false;$checks.BackColor=$panelColor;$checks.ForeColor=$fg;$w.Controls.Add($checks)
foreach($id in $choices){
 $label=$id
 if($row.preset_names){$prop=$row.preset_names.PSObject.Properties[[string]$id];if($prop -and $prop.Value){$label=[string]$prop.Value+' ('+$id+')'}}
 [void]$checks.Items.Add($label,($initial -ccontains $id))
}
$clear=New-Object Windows.Forms.Button;$clear.SetBounds(14,401,165,32);$clear.Text='Показать все';$w.Controls.Add($clear)
$note=New-Object Windows.Forms.Label;$note.SetBounds(14,438,462,25);$note.ForeColor=$muted;$note.Text='Пустой список = аргумент будет удалён.';$w.Controls.Add($note)
$apply=New-Object Windows.Forms.Button;$apply.Text='Применить';$apply.SetBounds(225,468,120,32);$apply.BackColor=$accent;$w.Controls.Add($apply)
$cancel=New-Object Windows.Forms.Button;$cancel.Text='Отмена';$cancel.SetBounds(355,468,121,32);$cancel.DialogResult='Cancel';$w.CancelButton=$cancel;$w.Controls.Add($cancel)
foreach($btn in @($clear,$apply,$cancel)){$btn.FlatStyle='Flat';$btn.ForeColor=$fg;if($btn -ne $apply){$btn.BackColor=$panelColor}}
$statePicker=@{Values=@()}
$clear.Add_Click({for($i=0;$i -lt $checks.Items.Count;$i++){$checks.SetItemChecked($i,$false)}})
$apply.Add_Click({
 $ids=@(foreach($i in $checks.CheckedIndices){$choices[[int]$i]})
 if($ids.Count -ge $choices.Count){[void][Windows.Forms.MessageBox]::Show($w,'Оставьте хотя бы один пресет.','Пресеты','OK','Warning');return}
 $statePicker.Values=$ids;$w.DialogResult='OK';$w.Close()
})
try{if($w.ShowDialog($owner) -eq 'OK'){return [pscustomobject]@{Values=@($statePicker.Values)}}}finally{$w.Dispose()}
}

function Test-ArgumentSelection([string]$text,$catalog,[bool]$isComfy,[bool]$cpu,[bool]$nativeForge=$false){
$entries=@(Split-ArgumentText $text);$seen=@{};$groups=@{};$unknown=@();$lookup=@{}
if(-not $isComfy){Assert-ForgePresetSelection $entries $catalog}
foreach($row in @($catalog.rows)){foreach($alias in @($row.aliases)){$lookup[$alias]=$row}}
if($isComfy -and $cpu -and $lookup.ContainsKey('--cpu') -and $lookup['--cpu'].group){$groups[$lookup['--cpu'].group]='--cpu'}
foreach($a in $entries){
if(($nativeForge -and $a.Flag -eq '--port') -or (-not $nativeForge -and (Get-ArgumentManaged $isComfy) -contains $a.Flag)){throw ('Аргумент управляется отдельно: '+$a.Flag)}
if($a.Flag -in @('--help','--exit','--version','--dump-sysinfo')){throw ('Этот аргумент не предназначен для постоянного запуска: '+$a.Flag)}
if(-not $lookup.ContainsKey($a.Flag)){$unknown+= $a.Flag;continue}
$row=$lookup[$a.Flag];$n=$a.Values.Count
if($seen.ContainsKey($row.flag) -and $row.action -notin @('append','append_const','count','extend')){throw ('Повтор аргумента: '+$a.Flag)};$seen[$row.flag]=$true
if($row.group){if($groups.ContainsKey($row.group) -and $groups[$row.group] -ne $row.flag){throw ('Несовместимые аргументы: '+$groups[$row.group]+' и '+$a.Flag)};$groups[$row.group]=$row.flag}
$arity=[string]$row.arity
if(($arity -match '^\d+$' -and $n -ne [int]$arity) -or ($arity -eq '?' -and $n -gt 1) -or ($arity -eq '+' -and $n -eq 0)){throw ('Проверьте количество значений для '+$a.Flag+' (ожидается: '+$arity+')')}
if(@($row.choices | Where-Object {$_}).Count){foreach($v in @($a.Values)){if($row.choices -cnotcontains $v){throw ('Недопустимое значение '+$v+' для '+$a.Flag)}}}
}
return @($unknown | Sort-Object -Unique)
}
function Show-ArgumentEditor([string]$r,[string]$py,[bool]$isComfy){
$kind=if($isComfy){'ComfyUI'}else{Get-ForgeKind $r}
$file=if($isComfy){Join-Path $r 'Start-ShaDar.bat'}else{Get-SelectedForgeLauncher $r $true}
$nativeForge=(-not $isComfy -and (Split-Path -Leaf $file) -ieq 'webui-user.bat')
$cat=Get-ArgumentCatalog $r $py $isComfy
$useUv=(-not $isComfy -and @($cat.rows | Where-Object {$_.flag -in @('--uv','--uv-symlink','--uv-local-cache')}).Count -gt 0)
$init=if($nativeForge){Read-NativeForgeArguments $file}else{Read-LauncherArguments $file $isComfy $useUv}
if(-not $isComfy -and -not (Test-Path -LiteralPath $file -PathType Leaf) -and -not @($cat.rows | Where-Object {$_.flag -eq '--uv'}).Count){$init.Extra=''}
$d=New-Object Windows.Forms.Form;$d.Text="Аргументы запуска — $kind"+$(if(-not $isComfy){" — "+(Split-Path -Leaf $file)});$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(1000,690);$d.FormBorderStyle='FixedDialog';$d.MaximizeBox=$false;$d.MinimizeBox=$false;$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font;$d.AutoScaleMode='Dpi'
$hint=New-Object Windows.Forms.Label;$hint.SetBounds(12,9,976,42);$hint.Text="$r`nНайдено аргументов: $(@($cat.rows).Count). Источник: файлы этой сборки. $(if(-not $isComfy -and $useUv){'--uv можно включить или отключить. Дополнительные флаги uv также активируют uv.'})";$d.Controls.Add($hint)
$pl=New-Object Windows.Forms.Label;$pl.Text='Порт';$pl.SetBounds(12,56,65,28);$d.Controls.Add($pl)
$pn=New-Object Windows.Forms.NumericUpDown;$pn.SetBounds(72,52,110,30);$pn.Minimum=1;$pn.Maximum=65535;$pn.Value=$init.Port;$pn.BackColor=$panelColor;$pn.ForeColor=$fg;$d.Controls.Add($pn)
$browser=New-Object Windows.Forms.CheckBox;$browser.Text='Открывать браузер';$browser.SetBounds(200,53,230,30);$browser.Checked=$init.Browser;$browser.Visible=$isComfy;$d.Controls.Add($browser)
$cpu=New-Object Windows.Forms.CheckBox;$cpu.Text='Запуск на CPU';$cpu.SetBounds(440,53,155,30);$cpu.Visible=$isComfy;$cpu.Checked=$init.Cpu;$d.Controls.Add($cpu)
$noProxy=New-Object Windows.Forms.CheckBox;$noProxy.Text='Обход прокси для localhost (NO_PROXY)';$noProxy.SetBounds(200,53,520,30);$noProxy.Visible=(-not $isComfy);$noProxy.Checked=if($isComfy -or $nativeForge){$init.NoProxy}else{$forgeNoProxy.Checked};$d.Controls.Add($noProxy)
$imp=New-Object Windows.Forms.Button;$imp.Text='Прочитать другой BAT';$imp.SetBounds(730,50,258,34);$d.Controls.Add($imp)
$sl=New-Object Windows.Forms.Label;$sl.Text='Поиск:';$sl.SetBounds(12,97,82,26);$d.Controls.Add($sl)
$search=New-Object Windows.Forms.TextBox;$search.SetBounds(95,94,467,30);$search.BackColor=$panelColor;$search.ForeColor=$fg;$d.Controls.Add($search)
$filter=New-Object Windows.Forms.ComboBox;$filter.SetBounds(574,94,414,30);$filter.DropDownStyle='DropDownList';$filter.BackColor=$panelColor;$filter.ForeColor=$fg;[void]$filter.Items.AddRange(@('Все аргументы','Выбранные','Основные','Ускорение','Память / устройство','Установка','Диагностика','Прочие'));$filter.SelectedIndex=0;$d.Controls.Add($filter)
$list=New-Object Windows.Forms.ListView;$list.SetBounds(12,132,976,275);$list.View='Details';$list.FullRowSelect=$true;$list.MultiSelect=$false;$list.HideSelection=$false;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
[void]$list.Columns.Add('Вкл.',50);[void]$list.Columns.Add('Аргумент',270);[void]$list.Columns.Add('Категория',165);[void]$list.Columns.Add('Описание',463)
$info=New-Object Windows.Forms.TextBox;$info.SetBounds(12,415,976,62);$info.Multiline=$true;$info.ReadOnly=$true;$info.ScrollBars='Vertical';$info.BackColor=$panelColor;$info.ForeColor=$fg;$d.Controls.Add($info)
$vl=New-Object Windows.Forms.Label;$vl.Text='Значение:';$vl.SetBounds(12,487,85,25);$d.Controls.Add($vl)
$value=New-Object Windows.Forms.ComboBox;$value.SetBounds(100,483,455,29);$value.DropDownStyle='DropDown';$value.BackColor=$panelColor;$value.ForeColor=$fg;$d.Controls.Add($value)
$add=New-Object Windows.Forms.Button;$add.Text='Добавить / изменить';$add.SetBounds(567,480,237,33);$d.Controls.Add($add)
$remove=New-Object Windows.Forms.Button;$remove.Text='Убрать';$remove.SetBounds(814,480,174,33);$d.Controls.Add($remove)
$el=New-Object Windows.Forms.Label;$el.Text='Дополнительные аргументы (можно редактировать вручную):';$el.SetBounds(12,520,976,24);$d.Controls.Add($el)
$extra=New-Object Windows.Forms.TextBox;$extra.SetBounds(12,545,976,53);$extra.Multiline=$true;$extra.ScrollBars='Vertical';$extra.BackColor=$panelColor;$extra.ForeColor=$fg;$extra.Text=$init.Extra;$d.Controls.Add($extra)
$preview=New-Object Windows.Forms.Label;$preview.SetBounds(12,603,976,38);$preview.ForeColor=$muted;$d.Controls.Add($preview)
$reset=New-Object Windows.Forms.Button;$reset.Text='Сбросить';$reset.SetBounds(12,648,120,33);$d.Controls.Add($reset)
$copy=New-Object Windows.Forms.Button;$copy.Text='Копировать';$copy.SetBounds(142,648,140,33);$d.Controls.Add($copy)
$presetRow=$cat.rows | Where-Object {$_.flag -eq '--disable-preset'} | Select-Object -First 1
$presetBtn=New-Object Windows.Forms.Button;$presetBtn.Text='Скрыть пресеты...';$presetBtn.SetBounds(292,648,200,33);$presetBtn.Visible=(-not $isComfy);$presetBtn.Enabled=(-not $isComfy -and $null -ne $presetRow -and @($presetRow.choices | Where-Object {$_}).Count -gt 0);$d.Controls.Add($presetBtn)
if(-not $isComfy){
 if($presetBtn.Enabled){Log ('Пресеты Forge: '+(@($presetRow.choices) -join ', ')+'; источник аргумента: '+$presetRow.source+$(if($presetRow.preset_source){'; список: '+$presetRow.preset_source}))}
 else{Log 'Скрыть пресеты: аргумент или список архитектур не найден в выбранной сборке.';$presetBtn.Text='Пресеты недоступны'}
}
$save=New-Object Windows.Forms.Button;$save.Text='Сохранить BAT';$save.SetBounds(660,648,170,33);$save.BackColor=$accent;$d.Controls.Add($save)
$cancelBtn=New-Object Windows.Forms.Button;$cancelBtn.Text='Отмена';$cancelBtn.SetBounds(840,648,148,33);$cancelBtn.DialogResult='Cancel';$d.CancelButton=$cancelBtn;$d.Controls.Add($cancelBtn)
foreach($btn in @($imp,$add,$remove,$reset,$copy,$presetBtn,$save,$cancelBtn)){$btn.FlatStyle='Flat';$btn.ForeColor=$fg;if($btn -ne $save){$btn.BackColor=$panelColor}}
$state=@{Refreshing=$false;Saved=$false;Command='';Error=''}
$managed=if($nativeForge){@('--port')}else{@(Get-ArgumentManaged $isComfy)}
$rows=@(foreach($row in @($cat.rows)){if($managed -contains $row.flag -or $row.flag -in @('--help','--exit','--version','--dump-sysinfo')){continue};$description=Get-ArgumentDescription $row.flag;if(-not $description){$description=$row.help};if(-not $description){$description='Описание не задано в исходниках'};[pscustomobject]@{Row=$row;Description=$description;Category=(Get-ArgumentCategory $row.flag)}})
$buildPreview={
$baseArgs=if($isComfy){'--listen 127.0.0.1 --port '+[int]$pn.Value+$(if($browser.Checked){' --auto-launch'}else{' --disable-auto-launch'})+$(if($cpu.Checked){' --cpu'}else{''})}elseif($nativeForge -and -not $init.HasPort -and [int]$pn.Value -eq 7860){''}else{'--port '+[int]$pn.Value}
$state.Command=($baseArgs+' '+$extra.Text.Trim()).Trim()
$preview.Text='Итог: '+$state.Command+$(if(-not $isComfy -and $noProxy.Checked){"`r`nNO_PROXY: localhost, 127.0.0.1, ::1"})
}
$render={
if($state.Refreshing){return};$state.Refreshing=$true
try{
$oldFlag=if($list.SelectedItems.Count){$list.SelectedItems[0].Tag.Row.flag}else{''};$active=@{}
try{foreach($a in @(Split-ArgumentText $extra.Text)){$active[$a.Flag]=$a}}catch{}
$q=$search.Text.Trim();$mode=[string]$filter.SelectedItem
$list.BeginUpdate();try{$list.Items.Clear();foreach($entry in $rows){
$row=$entry.Row;$on=$false;foreach($alias in @($row.aliases)){if($active.ContainsKey($alias)){$on=$true}}
if($mode -eq 'Выбранные' -and -not $on){continue};if($mode -notin @('Все аргументы','Выбранные') -and $entry.Category -ne $mode){continue}
if($q -and ($row.flag+' '+$entry.Description+' '+$row.help).IndexOf($q,[StringComparison]::OrdinalIgnoreCase) -lt 0){continue}
$item=New-Object Windows.Forms.ListViewItem($(if($on){'Да'}else{''}));$item.Tag=$entry
[void]$item.SubItems.Add($row.flag);[void]$item.SubItems.Add($entry.Category);[void]$item.SubItems.Add([string]$entry.Description);[void]$list.Items.Add($item)
if($row.flag -eq $oldFlag){$item.Selected=$true}
}}finally{$list.EndUpdate()}
& $buildPreview
}finally{$state.Refreshing=$false}
if($selectRow){& $selectRow}
}
$selectRow={
if($state.Refreshing){return};$value.Items.Clear();$value.Text='';$info.Text=''
if($list.SelectedItems.Count -ne 1){$add.Enabled=$false;$remove.Enabled=$false;$value.Enabled=$false;return}
$entry=$list.SelectedItems[0].Tag;$row=$entry.Row;$add.Enabled=$true;$remove.Enabled=$true;$value.Enabled=($row.arity -ne '0')
foreach($ch in @($row.choices | Where-Object {$_})){[void]$value.Items.Add([string]$ch)}
try{foreach($a in @(Split-ArgumentText $extra.Text)){if($row.aliases -contains $a.Flag){$value.Text=($a.Values -join ' ');break}}}catch{}
$info.Text=($entry.Description+"`r`n"+$row.help+"`r`n"+'Значения: '+$row.arity+' | '+$row.source+$(if($row.group){' | Группа: '+$row.group}else{''})).Trim()
}
$change={param([bool]$enable)
try{
if($list.SelectedItems.Count -ne 1){return};$row=$list.SelectedItems[0].Tag.Row
$items=@(Split-ArgumentText $extra.Text | Where-Object {$row.aliases -notcontains $_.Flag})
if($enable){
$vals=@();if($value.Text.Trim()){$vals=@($value.Text.Trim() -split ' +')}
if($row.arity -eq '0'){$vals=@()}
$items+= [pscustomobject]@{Flag=$row.flag;Values=$vals;Inline=$false}
$candidate=Join-ArgumentText $items
# Validate before adding; existing conflicting flags are not silently removed.
[void](Test-ArgumentSelection $candidate $cat $isComfy $cpu.Checked $nativeForge)
$extra.Text=$candidate
}else{$extra.Text=Join-ArgumentText $items}
}catch{[void][Windows.Forms.MessageBox]::Show($d,$_.Exception.Message,'Аргументы','OK','Warning')}
}
$choosePresets={
try{
 $entries=@(Split-ArgumentText $extra.Text)
 $old=@($entries | Where-Object {$_.Flag -eq '--disable-preset'})
 # Also recognise the previously mistaken comma-separated spelling for correction in this dialog.
 $initial=@(foreach($a in $old){foreach($v in $a.Values){$v -split ','}})
 $known=@($presetRow.choices)
 $unknown=@($initial | Where-Object {$known -cnotcontains $_})
 if($unknown.Count){[void][Windows.Forms.MessageBox]::Show($d,('Недоступные в этой версии пресеты: '+($unknown -join ', ')+'. При применении они будут удалены из аргумента.'),'Пресеты','OK','Information')}
 $picked=Show-ForgePresetPicker $d $presetRow $initial
 if($null -eq $picked){return}
 $items=@($entries | Where-Object {$_.Flag -ne '--disable-preset'})
 if(@($picked.Values).Count){$items+=[pscustomobject]@{Flag='--disable-preset';Values=@($picked.Values);Inline=$false}}
 Assert-ForgePresetSelection $items $cat
 $extra.Text=Join-ArgumentText $items
}catch{[void][Windows.Forms.MessageBox]::Show($d,$_.Exception.Message,'Пресеты','OK','Warning')}
}
$presetBtn.Add_Click($choosePresets)
$list.Add_SelectedIndexChanged($selectRow)
$search.Add_TextChanged($render);$filter.Add_SelectedIndexChanged($render);$extra.Add_TextChanged($render)
$pn.Add_ValueChanged($buildPreview);$browser.Add_CheckedChanged($buildPreview);$cpu.Add_CheckedChanged($buildPreview);$noProxy.Add_CheckedChanged($buildPreview)
$add.Add_Click({if($presetBtn.Enabled -and $list.SelectedItems.Count -eq 1 -and $list.SelectedItems[0].Tag.Row.flag -eq '--disable-preset'){& $choosePresets}else{& $change $true}});$remove.Add_Click({& $change $false});$list.Add_DoubleClick({if($list.SelectedItems.Count -eq 1){$entry=$list.SelectedItems[0];if($presetBtn.Enabled -and $entry.Tag.Row.flag -eq '--disable-preset'){& $choosePresets}else{& $change ($entry.Text -ne 'Да')}}})
$reset.Add_Click({$pn.Value=if($isComfy){8188}else{7860};$browser.Checked=$false;$cpu.Checked=$false;if(-not $nativeForge){$noProxy.Checked=$true};$extra.Text=if(-not $nativeForge -and -not $isComfy -and $useUv -and @($cat.rows | Where-Object {$_.flag -eq '--uv'}).Count){'--uv'}else{''};& $render})
$copy.Add_Click({try{& $buildPreview;[Windows.Forms.Clipboard]::SetText($state.Command)}catch{[void][Windows.Forms.MessageBox]::Show($d,$_.Exception.Message)}})
$imp.Add_Click({
$picker=New-Object Windows.Forms.OpenFileDialog;$picker.Filter='BAT / CMD (*.bat;*.cmd)|*.bat;*.cmd';$picker.InitialDirectory=$r
try{if($picker.ShowDialog($d) -eq 'OK'){$loaded=if($nativeForge -and (Split-Path -Leaf $picker.FileName) -ieq 'webui-user.bat'){Read-NativeForgeArguments $picker.FileName}else{Read-LauncherArguments $picker.FileName $isComfy $useUv};$pn.Value=$loaded.Port;$browser.Checked=$loaded.Browser;$cpu.Checked=$loaded.Cpu;$noProxy.Checked=$loaded.NoProxy;$extra.Text=$loaded.Extra;& $render}}catch{[void][Windows.Forms.MessageBox]::Show($d,$_.Exception.Message,'Импорт BAT','OK','Warning')}finally{$picker.Dispose()}
})
$save.Add_Click({
try{
$unknown=@(Test-ArgumentSelection $extra.Text $cat $isComfy $cpu.Checked $nativeForge | Where-Object {$_})
if($unknown.Count -and [Windows.Forms.MessageBox]::Show($d,('Не найдены в прочитанных исходниках: '+($unknown -join ', ')+"`nОни могут быть добавлены расширением, но также могут мешать запуску. Сохранить?"),'Неизвестные аргументы','YesNo','Warning',[Windows.Forms.MessageBoxDefaultButton]::Button2) -ne 'Yes'){return}
if((Test-Path -LiteralPath $file) -and [Windows.Forms.MessageBox]::Show($d,"Обновить $file ?`nРезервная копия не создаётся. Другие BAT не изменятся.",'Сохранение BAT','YesNo','Question',[Windows.Forms.MessageBoxDefaultButton]::Button2) -ne 'Yes'){return}
$saved=$false
if($isComfy){$oldPort=$portBox.Value;$oldBrowser=$autoBrowser.Checked;$oldCpu=$launchCpu.Checked;$oldExtra=$launchArgs.Text;try{$portBox.Value=$pn.Value;$autoBrowser.Checked=$browser.Checked;$launchCpu.Checked=$cpu.Checked;$launchArgs.Text=$extra.Text.Trim();$saved=Make-Launcher $r $py $cpu.Checked -Confirmed}finally{if(-not $saved){$portBox.Value=$oldPort;$autoBrowser.Checked=$oldBrowser;$launchCpu.Checked=$oldCpu;$launchArgs.Text=$oldExtra}}}
elseif($nativeForge){& $buildPreview;$nativeArgs=$state.Command;if([int]$pn.Value -eq $init.Port -and $extra.Text.Trim() -ceq $init.Extra){$nativeArgs=$init.NativeLine.Value};$saved=Write-NativeForgeArguments $file $init.NativeLine $nativeArgs $noProxy.Checked}
else{$oldPort=$forgePort.Value;$oldBrowser=$forgeBrowser.Checked;$oldExtra=$forgeFlags.Text;$oldProxy=$forgeNoProxy.Checked;try{$forgePort.Value=$pn.Value;$forgeBrowser.Checked=$browser.Checked;$forgeFlags.Text=$extra.Text.Trim();$forgeNoProxy.Checked=$noProxy.Checked;$saved=Make-ForgeLauncher $r $useUv -Confirmed -ExactArguments}finally{if(-not $saved){$forgePort.Value=$oldPort;$forgeBrowser.Checked=$oldBrowser;$forgeFlags.Text=$oldExtra;$forgeNoProxy.Checked=$oldProxy}}}
if($saved){$state.Saved=$true;$d.DialogResult='OK';$d.Close()}
}catch{$script:bad++;Log ('Ошибка сохранения BAT: '+$_.Exception.Message);[void][Windows.Forms.MessageBox]::Show($d,$_.Exception.Message,'Сохранение','OK','Warning')}
})
try{& $render;& $selectRow;[void]$d.ShowDialog($form);if($state.Saved){$script:ok++}else{$script:skip++}}finally{$d.Dispose()}
}

function Get-LaunchExtra {
$extra=$launchArgs.Text.Trim()
if(-not $extra){return ''}
if($extra -notmatch '^[A-Za-z0-9_.,:/=+ -]+$' -or $extra -notmatch '^--[A-Za-z]'){throw 'Дополнительные аргументы: только простые флаги и значения без кавычек, путей с пробелами и специальных символов CMD.'}
if($extra -match '(?i)(^|\s)--(?:listen|port|auto-launch|disable-auto-launch|cpu)(?=\s|=|$)'){throw 'Порт, открытие браузера и CPU задаются отдельными настройками. --listen фиксирован на 127.0.0.1.'}
return ' '+$extra
}
function Make-Launcher([string]$r,[string]$py,[bool]$cpu=$false,[switch]$Confirmed) {
$file=Join-Path $r 'Start-ShaDar.bat'
if((Test-Path -LiteralPath $file) -and -not $Confirmed -and -not (Ask 'Заменить ранее созданный Start-ShaDar.bat? Ваши другие BAT не изменятся.')){Log 'BAT не изменён.';return $false}
$chosen=Get-EnvironmentCandidates $r $true | Where-Object {$_.Python -ieq $py} | Select-Object -First 1
if(-not $chosen){throw 'Не удалось определить путь к Python выбранной сборки.'};$relative=$chosen.Relative
$flag=if($autoBrowser.Checked){'--auto-launch'}else{'--disable-auto-launch'}
$cpuFlag=if($cpu){' --cpu'}else{''}
$extra=Get-LaunchExtra
$cmd=@('@echo off','setlocal DisableDelayedExpansion','cd /d "%~dp0" || exit /b 1',('"%~dp0'+$relative+'" -s main.py --listen 127.0.0.1 --port '+[int]$portBox.Value+' '+$flag+$cpuFlag+$extra),'set "RC=%ERRORLEVEL%"','if not "%RC%"=="0" pause','exit /b %RC%')
$cmd=@($cmd[0..1])+@('if defined NO_PROXY (set "NO_PROXY=localhost,127.0.0.1,::1,%NO_PROXY%") else set "NO_PROXY=localhost,127.0.0.1,::1"')+@($cmd[2..($cmd.Count-1)])
Write-ManagedLauncher $file $cmd;Log "Создан $file";return $true
}
function Inspect-Env([string]$r,[string]$py,[bool]$gpuRequired=$false) {
Log "Сборка: $r";Log "Python: $py"
$code=@'
import sys, importlib.metadata as m
print('Python:',sys.version.split()[0]);print('Executable:',sys.executable)
for n in ['torch','torchvision','torchaudio','xformers','sageattention','triton','triton-windows','flash-attn','ck','comfy-kitchen','comfy-aimdo']:
    try: print(n+':',m.version(n))
    except m.PackageNotFoundError: pass
import torch
print('Torch:',torch.__version__);print('CUDA runtime:',torch.version.cuda);print('CUDA available:',torch.cuda.is_available())
if torch.cuda.is_available():
    print('GPU:',torch.cuda.get_device_name(0))
    x=torch.zeros(1,device='cuda');torch.cuda.synchronize();print('CUDA allocation: OK')
if sys.argv[1]=='gpu' and not torch.cuda.is_available(): sys.exit(3)
'@
$mode=if($gpuRequired){'gpu'}else{'any'}
[void](Run-External $py @('-I','-c',$code,$mode) $r)
if($script:packageManager -eq 'pip'){[void](Run-Pip $r $py @('check'))}else{$uv=Find-Exe 'uv';[void](Run-External $uv @('--no-config','pip','check','--python',$py) $r)}
}
function Get-ChannelCudaList([bool]$nightly,[bool]$fetch=$false){
$key=if($nightly){'nightly'}else{'stable'}
if($fetch){
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$url=if($nightly){'https://download.pytorch.org/whl/nightly/'}else{'https://download.pytorch.org/whl/'}
$client=New-Object Net.Http.HttpClient;$client.Timeout=[TimeSpan]::FromSeconds(20)
try{
Log "Получение списка CUDA: $url"
$task=$client.GetStringAsync($url)
while(-not $task.IsCompleted){[Windows.Forms.Application]::DoEvents();Check-Cancel;[Threading.Thread]::Sleep(50)}
Check-Cancel;$html=$task.GetAwaiter().GetResult()
$names=@([regex]::Matches($html,'(?i)href\s*=\s*["''][^"''?#]*?(?:/|["''])?(cu\d{2,4}|cpu)/?["'']') | ForEach-Object {$_.Groups[1].Value.ToLowerInvariant()} | Sort-Object -Unique)
if(-not @($names | Where-Object {$_ -match '^cu\d+$'}).Count){throw 'Официальный индекс не вернул список CUDA.'}
$script:cudaIndexCache[$key]=@($names | Where-Object {$_ -ne 'cpu'} | Sort-Object { [int]($_.Substring(2)) } -Descending)+@('cpu')
Log ('Индексы: '+($script:cudaIndexCache[$key] -join ', ')+'. Наличие совместимых Windows wheel проверяется перед установкой.')
}finally{$client.Dispose()}
}
if($script:cudaIndexCache.ContainsKey($key)){return $script:cudaIndexCache[$key]}
if($nightly){return @('cu135','cu134','cu132','cu130','cu129','cu128','cu126','cu124','cu121','cu118','cu117','cu116','cu115','cu113','cu112','cu111','cu110','cu102','cu101','cu100','cu92','cu90','cu80','cpu')}
return @('cu134','cu132','cu130','cu129','cu128','cu126','cu124','cu121','cu118','cu117','cu116','cu115','cu113','cu111','cu110','cu102','cu101','cu100','cu92','cu91','cu90','cu80','cu75','cpu')
}
function Sync-CudaList($combo,[bool]$nightly,[bool]$fetch=$false,[bool]$channelChanged=$false){
if($script:syncCuda){return};$script:syncCuda=$true
try{
$list=@(Get-ChannelCudaList $nightly $fetch);$old=$combo.Text.Trim()
$combo.Items.Clear();foreach($v in $list){[void]$combo.Items.Add($v)}
if($old -and ($list -contains $old -or -not $channelChanged)){$combo.Text=$old}
elseif($nightly -and $list -contains 'cu132'){$combo.Text='cu132'}
elseif(-not $nightly -and $list -contains 'cu130'){$combo.Text='cu130'}
elseif($list.Count){$combo.Text=$list[0]}
}finally{$script:syncCuda=$false}
}
function Sync-ForgeTorchControls([bool]$channelChanged=$false){
$stock=$forgeTorch.SelectedIndex -eq 0
$forgeCuda.Enabled=(-not $stock -and -not $script:busy);$forgeTorchVersion.Enabled=$forgeCuda.Enabled;$forgeCudaRefresh.Enabled=$forgeCuda.Enabled
if($stock){$forgeComHint.Text='Штатный: версии из исходников Forge.'}
else{$forgeComHint.Text='Пустая версия = latest; список с сайта.';if($channelChanged){$forgeTorchVersion.Items.Clear();$forgeTorchVersion.Text='';Sync-CudaList $forgeCuda ($forgeTorch.SelectedIndex -eq 2) $false $true}}
}
function Get-TorchConfig {
$pv=$pyVersion.Text.Trim()
if($pv -notmatch '^3\.(10|11|12|13|14|15)(\.\d+)?$'){throw 'Укажите Python 3.10–3.15, например 3.13.12.'}
$abi='cp3'+$Matches[1]
$cuda=$cudaChoice.Text.Trim().ToLowerInvariant()
if($cuda -notmatch '^(cpu|cu[0-9]{2,4})$'){throw 'CUDA: укажите cu130, cu132, cpu или другой официальный индекс cuXXX.'}
$manual=$torchChoice.SelectedIndex -eq 2
$nightly=($torchChoice.SelectedIndex -eq 1) -or ($manual -and $torchChannel.SelectedIndex -eq 1)
$channel=if($nightly){'nightly/'}else{''}
$index='https://download.pytorch.org/whl/'+$channel+$cuda
return [pscustomobject]@{Python=$pv;Abi=$abi;Cuda=$cuda;Manual=$manual;Nightly=$nightly;Index=$index;Key=($index+'|'+$abi)}
}
# Match only CPython Windows x64 wheels; exclude free-threaded, Linux and ARM wheels.
function Get-WheelVersions([string]$html,[string]$abi,[bool]$nightly,[string]$cuda) {
$decoded=([Net.WebUtility]::HtmlDecode($html) -replace '(?i)%2b','+')
$pattern='(?i)torch-([0-9][A-Za-z0-9.+!_]*?)-'+[regex]::Escape($abi)+'-'+[regex]::Escape($abi)+'-win_amd64\.whl'
$found=@{}
foreach($m in [regex]::Matches($decoded,$pattern)){
$v=$m.Groups[1].Value.ToLowerInvariant()
if($v -notmatch '^(\d+)\.(\d+)\.(\d+)(?:\.dev(\d+))?(?:\+([a-z0-9.]+))?$'){continue}
$major=[int]$Matches[1];$minor=[int]$Matches[2];$patch=[int]$Matches[3];$dev=$Matches[4];$local=$Matches[5]
if($nightly -ne [bool]$dev){continue}
if($cuda -ne 'cpu' -and $local -ne $cuda){continue}
if($cuda -eq 'cpu' -and $local -and $local -ne 'cpu'){continue}
$date=if($dev){[long]$dev}else{0L}
$found[$v]=[pscustomobject]@{Version=$v;Major=$major;Minor=$minor;Patch=$patch;Date=$date}
}
return @($found.Values | Sort-Object -Property Major,Minor,Patch,Date -Descending | ForEach-Object {$_.Version})
}
function Sync-TorchControls {
$manual=($torchChoice.SelectedIndex -eq 2)
$enabled=$manual -and -not $script:busy
$torchChannel.Enabled=$enabled;$torchVersion.Enabled=$enabled;$versionsRefresh.Enabled=$enabled
if(-not $manual){$versionsHint.Text='Latest: uv подберёт совместимые torch, torchvision и torchaudio.'}
elseif(-not $script:versionListKey){$versionsHint.Text='Выберите канал и нажмите «Получить версии PyTorch» (или введите версию вручную).'}
}
function Invalidate-TorchVersions {
$script:versionListKey=''
$torchVersion.Items.Clear();$torchVersion.Text=''
Sync-TorchControls
}
function Get-OfficialTorchVersions([string]$pv,[string]$cuda,[bool]$nightly,[bool]$force=$false) {
if($pv -notmatch '^3\.(10|11|12|13|14|15)(\.\d+)?$'){throw 'Укажите Python 3.10–3.15.'}
$abi='cp3'+$Matches[1]
if($cuda -notmatch '^(cpu|cu\d{2,4})$'){throw 'Некорректный индекс CUDA.'}
$index='https://download.pytorch.org/whl/'+$(if($nightly){'nightly/'}else{''})+$cuda
$key=$index+'|'+$abi
if(-not $force -and $script:versionCache.ContainsKey($key)){return @($script:versionCache[$key])}
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol=[Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$client=New-Object Net.Http.HttpClient;$client.Timeout=[TimeSpan]::FromSeconds(25)
$client.DefaultRequestHeaders.UserAgent.ParseAdd('ShaDar-AI-Installer/0.2.31')
try{
$url=$index+'/torch/'
Log ('Индекс: '+$url+' | '+$abi+' | Windows x64')
$task=$client.GetStringAsync($url)
while(-not $task.IsCompleted){[Windows.Forms.Application]::DoEvents();Check-Cancel;[Threading.Thread]::Sleep(50)}
Check-Cancel;$html=$task.GetAwaiter().GetResult()
$versions=@(Get-WheelVersions $html $abi $nightly $cuda)
$script:versionCache[$key]=$versions
Log ('Найдено версий torch: '+$versions.Count)
return $versions
}finally{$client.Dispose()}
}
function Load-TorchVersions([bool]$force=$false) {
$cfg=Get-TorchConfig
if(-not $cfg.Manual){return}
$old=$torchVersion.Text.Trim()
$versions=@(Get-OfficialTorchVersions $cfg.Python $cfg.Cuda $cfg.Nightly $force)
$torchVersion.Items.Clear();foreach($v in $versions){[void]$torchVersion.Items.Add($v)}
$script:versionListKey=$cfg.Key
if($old){$torchVersion.Text=$old}elseif($versions.Count){$torchVersion.SelectedIndex=0}
$versionsHint.Text="Найдено версий torch: $($versions.Count). Совместимость остальных пакетов проверит uv."
if(-not $versions.Count){Log 'Нет подходящих wheel в этом индексе. Попробуйте другую CUDA, Python или канал.'}else{$script:ok++}
}
function Load-ForgeTorchVersions([bool]$force=$false) {
if($forgeTorch.SelectedIndex -eq 0){return}
$old=$forgeTorchVersion.Text.Trim();$nightly=$forgeTorch.SelectedIndex -eq 2
Sync-CudaList $forgeCuda $nightly $force
$versions=@(Get-OfficialTorchVersions $forgePy.Text.Trim() $forgeCuda.Text.Trim().ToLowerInvariant() $nightly $force)
$forgeTorchVersion.Items.Clear();foreach($v in $versions){[void]$forgeTorchVersion.Items.Add($v)}
$forgeTorchVersion.Text=$old
if($versions.Count){Log 'Выберите версию в списке Forge или оставьте поле пустым для latest.';$script:ok++}else{Log 'Нет подходящих Windows x64 wheel для выбранных Python/CUDA.'}
}
function Resolve-TorchSelection([string]$uv,[string]$pv,[string]$index,[string]$pre,[string[]]$packages,[string]$cwd){
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('shadar-torch-'+[Guid]::NewGuid().ToString('N')+'.in')
try{
[IO.File]::WriteAllLines($tmp,$packages,$utf8)
Log "Предварительная проверка PyTorch: Python $pv; Windows x64; $index. Проверка не создаёт venv."
$res=Run-External $uv @('--no-config','pip','compile',$tmp,'--python-version',$pv,'--python-platform','x86_64-pc-windows-msvc','--index-url',$index,'--prerelease',$pre,'--no-build','--no-header','--no-annotate','--no-progress','--color','never','--refresh') $cwd -AllowFailure
if($res.Code -ne 0){throw 'Выбранная комбинация PyTorch недоступна или проверка индекса не удалась. Установка PyTorch не начата. Измените канал, CUDA или Python; автоматического перехода на Stable нет.'}
$selected=@{}
foreach($line in $res.Out){if($line -match '^\s*(torch|torchvision|torchaudio)==([^\s;#]+)\s*$'){$selected[$Matches[1]]=$Matches[2]}}
$cuda=($index -split '/')[-1];$nightly=$index -match '/nightly/'
foreach($n in @('torch','torchvision','torchaudio')){if(-not $selected.ContainsKey($n)){throw "Предварительная проверка не вернула версию $n. Установка PyTorch не начата."}}
$v=$selected['torch'];if($nightly -ne ($v -match '\.dev\d+') -or ($cuda -ne 'cpu' -and $v -notlike ('*+'+$cuda)) -or ($cuda -eq 'cpu' -and $v -match '\+cu\d+$')){throw "Индекс вернул неподходящую версию torch: $v. Установка PyTorch не начата."}
foreach($n in @('torch','torchvision','torchaudio')){Log "Подтверждён $n = $($selected[$n])";"$n==$($selected[$n])"}
}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Assert-TorchSelection([string]$r,[string]$py,[string[]]$pins){
$installed=Get-Packages $py $r
foreach($pin in $pins){$n,$v=$pin -split '==',2;if(-not $installed.ContainsKey($n) -or $installed[$n] -ne $v){throw "Установленный $n не соответствует подтверждённой версии $v."}}
}
function Get-TorchInstallArgs($cfg,[string]$py) {
$pack=@('torch','torchvision','torchaudio')
if($cfg.Manual){
$v=$torchVersion.Text.Trim().ToLowerInvariant()
if($v -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cpu|cu[0-9]{2,4}))?$'){throw 'Введите версию PyTorch, например 2.14.0 или 2.16.0.dev20261031+cu132.'}
if($cfg.Nightly -ne ($v -match '\.dev\d+')){throw 'Версия не соответствует выбранному каналу Stable/Nightly.'}
if($v.Contains('+') -and ($v.Split('+')[1] -ne $cfg.Cuda)){throw 'Суффикс версии PyTorch не совпадает с выбранной CUDA/CPU.'}

$pack[0]='torch=='+$v
}
$pre=if($cfg.Nightly){'allow'}else{'disallow'}
return @('--no-config','pip','install','--python',$py,'--index-url',$cfg.Index,'--prerelease',$pre,'--no-progress','--color','never','--no-build')+@($pack)
}
# Check remote access before cloning; never erase a partially populated destination.
function Clone-Repository([string]$git,[string]$url,[string]$dest,[string]$cwd) {
Log 'Проверка доступа к репозиторию GitHub (HEAD)...'
[void](Run-External $git @('ls-remote','--exit-code',$url,'HEAD') $cwd)
Check-Cancel
Log 'Доступ подтверждён. Клонирование с отображением прогресса...'
try {
[void](Run-External $git @('clone','--progress',$url,$dest) $cwd)
Log 'Клонирование завершено.'
} catch {
if(Test-Path -LiteralPath $dest -PathType Container){
Log ('После прерванного клонирования проверьте папку '+$dest+'. Если в ней остались файлы, для повторной установки выберите новую пустую папку. Автоматического удаления нет.')
}
throw
}
}
# Optional recommended components. Use the same protected installer as core and nodes.
function Install-LegacyManager([string]$r,[string]$py) {
$dir=Join-Path $r 'custom_nodes';[void][IO.Directory]::CreateDirectory($dir)
$dest=Join-Path $dir 'comfyui-manager'
$found=@(Get-ChildItem -LiteralPath $dir -Directory -Force | Where-Object {$_.Name -match '(?i)^comfyui[-_]manager(?:[-_]main|[-_]master|[-_]\d+)?$'})
if($found.Count -gt 1){throw 'Найдено несколько папок ComfyUI-Manager. Устраните дубликаты вручную.'}
if($found.Count -eq 1){
if($found[0].Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Папка Manager является ссылкой; автоматическое обслуживание отменено.'}
$dest=$found[0].FullName;Log ('Manager уже существует: '+$dest+'; код не заменяется.')
}else{
Log 'Установка ComfyUI-Manager как обычной кастомной ноды (Git)...'
$git=Find-Exe 'git';Clone-Repository $git 'https://github.com/Comfy-Org/ComfyUI-Manager.git' $dest $dir
}
$req=Join-Path $dest 'requirements.txt'
if(-not (Test-Path -LiteralPath (Join-Path $dest '__init__.py') -PathType Leaf) -or -not (Test-Path -LiteralPath $req -PathType Leaf)){throw 'В папке Manager отсутствует __init__.py или requirements.txt. Проверьте полноту клонирования; файлы не удалены.'}
Install-Requirements $r $py $req
Log 'ComfyUI-Manager: код и зависимости подготовлены в custom_nodes. Флаг --enable-manager не нужен.';$script:ok++
return $true
}
function Install-Crystools([string]$r,[string]$py) {
$dir=Join-Path $r 'custom_nodes';[void][IO.Directory]::CreateDirectory($dir)
$dest=Join-Path $dir 'ComfyUI-Crystools'
$found=@(Get-ChildItem -LiteralPath $dir -Directory -Force | Where-Object {$_.Name -match '(?i)^comfyui[-_]crystools(?:[-_]main|[-_]master)?$'})
if($found.Count -gt 1){throw 'Найдено несколько папок Crystools. Устраните дубликаты вручную.'}
if($found.Count -eq 1){
if($found[0].Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Папка Crystools является ссылкой; автоматическое обслуживание отменено.'}
$dest=$found[0].FullName;Log ('Crystools уже существует: '+$dest+'; код не заменяется.')
}else{
$git=Find-Exe 'git';Clone-Repository $git 'https://github.com/crystian/ComfyUI-Crystools.git' $dest $dir
}
$req=Join-Path $dest 'requirements.txt'
if(-not (Test-Path -LiteralPath $req -PathType Leaf)){throw 'В Crystools не найден requirements.txt. Проверьте папку ноды.'}
Install-Requirements $r $py $req
Log 'Crystools: код и зависимости подготовлены.';$script:ok++
}
function Install-Recommended([string]$r,[string]$py,[bool]$manager,[bool]$crystools) {
$enabled=$false
if($manager){
try{$enabled=Install-LegacyManager $r $py}catch{Check-Cancel;if($script:unsafeChange){throw};$script:bad++;Log ('Manager: '+$_.Exception.Message)}
}
if($crystools){
try{Install-Crystools $r $py}catch{Check-Cancel;if($script:unsafeChange){throw};$script:bad++;Log ('Crystools: '+$_.Exception.Message)}
}
return $enabled
}
function Disable-IntegratedManagerLauncher([string]$r) {
$file=Join-Path $r 'Start-ShaDar.bat'
if(-not (Test-Path -LiteralPath $file -PathType Leaf)){Log 'Обычному Manager не нужны дополнительные аргументы запуска. Пользовательские BAT не изменены.';return}
# Only edit the exact generated launcher shape; never rewrite arbitrary user scripts.
$raw=[IO.File]::ReadAllBytes($file)
if(@($raw | Where-Object {$_ -gt 127}).Count){Log 'BAT не изменён: нестандартная кодировка. Если включён встроенный Manager, уберите его флаги вручную.';$script:skip++;return}
$lines=[IO.File]::ReadAllLines($file,[Text.Encoding]::ASCII)
if($lines.Count -ne 7 -or $lines[0] -cne '@echo off' -or $lines[1] -cne 'setlocal DisableDelayedExpansion' -or $lines[2] -cne 'cd /d "%~dp0" || exit /b 1' -or $lines[4] -cne 'set "RC=%ERRORLEVEL%"' -or $lines[5] -cne 'if not "%RC%"=="0" pause' -or $lines[6] -cne 'exit /b %RC%' -or $lines[3] -notmatch '^"%~dp0[^"\r\n]+" -s main\.py --listen 127\.0\.0\.1 --port [0-9]+ (?:--auto-launch|--disable-auto-launch)(?: [A-Za-z0-9_.,:/=+ -]+)?$'){
Log 'BAT не изменён: пользовательский формат. Если включён встроенный Manager, уберите его флаги вручную.';$script:skip++;return
}
$pattern='(?i) +--(?:enable-manager-legacy-ui|enable-manager|disable-manager-ui)(?= +|$)'
if($lines[3] -notmatch $pattern){return}
if(-not (Ask 'В Start-ShaDar.bat найдены флаги встроенного Manager. Убрать только эти флаги для запуска обычного Manager из custom_nodes? Остальные параметры останутся, резервные копии не создаются.')){Log 'BAT не изменён. Не запускайте одновременно два Manager; при необходимости уберите флаги вручную.';$script:skip++;return}
$lines[3]=[regex]::Replace($lines[3],$pattern,'')
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllLines($tmp,$lines,[Text.Encoding]::ASCII);[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value);Log 'Из Start-ShaDar.bat убраны флаги встроенного Manager; остальные параметры сохранены.'}
finally{if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}}
}
function Do-InstallRecommended {
$r=Get-Root;$py=Get-Python $r
if(-not ($addManager.Checked -or $addCrystools.Checked)){Log 'Выберите Manager и/или Crystools в разделе новой установки.';return}
$names=@();if($addManager.Checked){$names+='ComfyUI-Manager'};if($addCrystools.Checked){$names+='Crystools'}
if(-not (Ask ("Доустановить: "+($names -join ', ')+"`n$r`nЗакройте ComfyUI. Зависимости устанавливаются с защитой PyTorch. Manager устанавливается в custom_nodes. Если Start-ShaDar.bat содержит флаги встроенного Manager, будет предложено убрать их без резервной копии. Остальные BAT не изменяются. Продолжить?"))){return}
$enabled=Install-Recommended $r $py $addManager.Checked $addCrystools.Checked
if($enabled){Disable-IntegratedManagerLauncher $r}
}
function New-Installation {
$cfg=Get-TorchConfig;$pv=$cfg.Python;$cpu=$cfg.Cuda -eq 'cpu'
if(-not (Choose-PackageManager)){return}
# Validate manually entered version before creating files or downloading Python.
$requested=@(Get-TorchInstallArgs $cfg 'python.exe')
$newExtra=Get-LaunchExtra
if($addManager.Checked -and $newExtra -match '(?i)(^|\s)--(?:enable-manager|enable-manager-legacy-ui|disable-manager-ui)(?=\s|$)'){throw 'Для обычного Manager из custom_nodes уберите флаги встроенного Manager из дополнительных аргументов запуска.'}
$dest=Select-Folder 'Выберите НОВУЮ пустую папку для установки ComfyUI' $rootBox.Text
if(-not $dest){return}
if(@(Get-ChildItem -LiteralPath $dest -Force -ErrorAction Stop).Count -gt 0){throw 'Папка должна быть пустой. Существующую сборку не перезаписываю.'}
$description=if($cfg.Manual){$torchVersion.Text}else{$torchChoice.Text}
$names=@();if($addManager.Checked){$names+='ComfyUI-Manager'};if($addCrystools.Checked){$names+='Crystools'}
$extraDescription=if($names.Count){$names -join ", "}else{'без дополнительных компонентов'}
if(-not (Ask "Установить ComfyUI в:`n$dest`nPython $pv; PyTorch $description; $($cfg.Cuda).`nИндекс: $($cfg.Index)`nДополнительно: $extraDescription`nПотребуются интернет и несколько ГБ места. Продолжить?")){return}
if(-not (Ensure-Basics)){return}
$git=Find-Exe 'git';$uv=Find-Exe 'uv'
$pins=@(Resolve-TorchSelection $uv $pv $cfg.Index $(if($cfg.Nightly){'allow'}else{'disallow'}) @($requested | Select-Object -Last 3) (Split-Path -Parent $dest))
Clone-Repository $git 'https://github.com/Comfy-Org/ComfyUI.git' $dest (Split-Path -Parent $dest)
Log 'Следующий этап: создание виртуального окружения Python...'
$r=Resolve-Root $dest;if(-not $r){throw 'После клонирования не найдено ядро ComfyUI.'}
Choose-NewCoreVersion $git $r 'ComfyUI'
$venvArgs=@('--no-config','venv','--python',$pv);if($script:packageManager -eq 'pip'){$venvArgs+='--seed'}
[void](Run-External $uv ($venvArgs+@((Join-Path $r 'venv'))) $r)
$py=Join-Path $r 'venv\Scripts\python.exe';if(-not (Test-Path -LiteralPath $py -PathType Leaf)){throw 'uv не создал python.exe.'}
$torchArgs=@(Get-TorchInstallArgs $cfg $py);$torchArgs=@($torchArgs[0..($torchArgs.Count-4)])+@($pins)
Log 'Разрешение совместимых версий torch / torchvision / torchaudio...'
Install-SelectedTorch $r $py $cfg.Index $(if($cfg.Nightly){'allow'}else{'disallow'}) $pins $torchArgs
Assert-TorchSelection $r $py $pins
$installed=Get-Packages $py $r
if(-not $cpu -and $installed.ContainsKey('torch') -and $installed['torch'] -notlike ('*+'+$cfg.Cuda)){throw 'Установленная сборка torch не соответствует выбранному CUDA-индексу.'}
if($cpu -and $installed.ContainsKey('torch') -and $installed['torch'] -match '\+cu[0-9]+$'){throw 'Вместо CPU обнаружена CUDA-сборка torch.'}
foreach($pkg in @('torch','torchvision','torchaudio')){if(-not $installed.ContainsKey($pkg)){throw "После установки отсутствует $pkg"};Log "$pkg = $($installed[$pkg])"}
Install-Requirements $r $py (Join-Path $r 'requirements.txt')
Inspect-Env $r $py (-not $cpu)
[void](Add-Root $r);$rootBox.Text=$r;Refresh-Env;$pythonBox.SelectedItem=$py;$script:ok++
[void](Install-Recommended $r $py $addManager.Checked $addCrystools.Checked)
[void](Make-Launcher $r $py ($cpu -or $launchCpu.Checked))
if($script:bad -gt 0){Log 'Ядро установлено. Не все дополнительные компоненты установились; их можно доустановить отдельно.'}
}
function Do-Update {
$r=Get-Root;$py=$null;if($withDeps.Checked){$py=Get-Python $r;[void](Find-Exe 'uv')}
if(-not (Ask "Обновить ядро ComfyUI?`n$r`nЗакройте запущенный ComfyUI. Локальные изменения Git не будут удалены. При конфликте зависимостей обновление кода уже может быть выполнено.")){return}
if(-not (Update-Git $r)){$script:skip++;return}
if($withDeps.Checked){Install-Requirements $r $py (Join-Path $r 'requirements.txt')};$script:ok++
}
function Do-InstallNode {
$r=Get-Root;$py=$null;if($withDeps.Checked){$py=Get-Python $r;[void](Find-Exe 'uv')}
$url=Input-Url;if(-not $url){return}
if($url -notmatch '^https://github\.com/([A-Za-z0-9][A-Za-z0-9-]*)/([A-Za-z0-9_.-]+?)(?:\.git)?/?$'){throw 'Разрешены только HTTPS-ссылки на репозиторий GitHub без параметров.'}
$owner=$Matches[1];$name=$Matches[2];if($name -in @('.','..') -or $name -match '[. ]$' -or $name -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)'){throw 'Недопустимое имя папки.'}
$url="https://github.com/$owner/$name.git";$dir=Join-Path $r 'custom_nodes';$dest=Join-Path $dir $name
if(Test-Path -LiteralPath $dest){throw 'Нода с таким именем уже существует.'}
if(-not (Ask "Клонировать $url`nв $dest?`nКастомные ноды и их зависимости могут выполнять произвольный код. Устанавливайте только доверенные проекты. Закройте ComfyUI.")){return}
[void][IO.Directory]::CreateDirectory($dir);$git=Find-Exe 'git'
Clone-Repository $git $url $dest $dir
if($withDeps.Checked){Install-Requirements $r $py (Join-Path $dest 'requirements.txt')}
if(Test-Path -LiteralPath (Join-Path $dest 'install.py')){Log 'У ноды есть install.py. Автоматически не запускается: проверьте документацию автора.'}
$script:ok++
}
function Do-UpdateNodes {
$r=Get-Root;$py=$null;if($withDeps.Checked){$py=Get-Python $r;[void](Find-Exe 'uv')}
$nodes=@(Get-Nodes $r | Where-Object {Test-Path -LiteralPath (Join-Path $_ '.git')})
if(-not $nodes.Count){Log 'Git-репозитории кастомных нод не найдены.';return}
$chosen=@(Choose-Nodes $nodes 'Какие ноды обновить?');if(-not $chosen.Count){return}
if(-not (Ask "Обновить $($chosen.Count) нод?`nЗакройте ComfyUI. Устанавливайте зависимости только доверенных проектов.")){return}
foreach($n in $chosen){Check-Cancel;try{Log ('--- '+$n);if(-not (Update-Git $n)){$script:skip++;continue};if($withDeps.Checked){Install-Requirements $r $py (Join-Path $n 'requirements.txt')};$script:ok++}catch{Check-Cancel;if($script:unsafeChange){throw};$script:bad++;Log ('ОШИБКА: '+$_.Exception.Message)}}
}
function Do-Deps {
if(-not (Choose-PackageManager)){return}
$r=Get-Root;$py=Get-Python $r;[void](Find-Exe 'uv')
$nodes=@(Get-Nodes $r | Where-Object {Test-Path -LiteralPath (Join-Path $_ 'requirements.txt') -PathType Leaf})
$chosen=@(Choose-Nodes $nodes 'Установить зависимости для:' $true);if(-not $chosen.Count){return}
if(-not (Ask "Установить зависимости в:`n$py`nЗакройте ComfyUI. Сначала выбранный менеджер рассчитает изменения; при замене защищённого пакета установка будет отменена. Доверяете выбранным источникам?")){return}
foreach($n in $chosen){Check-Cancel;try{$d=if($n -eq '@CORE@'){$r}else{$n};Install-Requirements $r $py (Join-Path $d 'requirements.txt');$script:ok++}catch{Check-Cancel;if($script:unsafeChange){throw};$script:bad++;Log ('ОШИБКА: '+$_.Exception.Message)}}
if($script:packageManager -eq 'pip'){[void](Run-Pip $r $py @('check'))}else{$uv=Find-Exe 'uv';[void](Run-External $uv @('--no-config','pip','check','--python',$py) $r)}
}
function Run-Operation([string]$title,[scriptblock]$action,[bool]$prompt=$true) {
if($script:busy){return}
$script:busy=$true;$script:cancel=$false;$script:packageManager='uv';$script:ok=0;$script:bad=0;$script:skip=0;$script:unsafeChange=$false
foreach($c in $inputs){$c.Enabled=$false};$stop.Enabled=$true;$bar.Style='Marquee';$bar.MarqueeAnimationSpeed=25;$status.Text=$title
Log ('========== '+$title+' ==========')
$result='Операция завершена'
try {& $action;Check-Cancel;if($script:bad -gt 0){$result='Завершено с ошибками'}elseif($script:skip -gt 0){$result='Завершено с пропусками'}elseif($script:ok -eq 0){$result='Нет подтверждённых изменений'}}
catch {if($script:cancel){$result='Остановка запрошена';Log $_.Exception.Message}else{$script:bad++;$result='Ошибка';Log $_.Exception.Message}}
finally {$script:busy=$false;foreach($c in $inputs){$c.Enabled=$true};Sync-TorchControls;Sync-ForgeTorchControls;$stop.Enabled=$false;$bar.Style='Blocks';$bar.Value=0;$status.Text="$result | OK: $script:ok | Ошибок: $script:bad | Пропущено: $script:skip";Log $status.Text}
if($prompt){$answer=[Windows.Forms.MessageBox]::Show($form,($status.Text+"`n`nВернуться в главное меню?`nДа — продолжить работу, Нет — закрыть программу."),'ShaDar AI Installer','YesNo','Information',[Windows.Forms.MessageBoxDefaultButton]::Button1);if($answer -eq 'No'){$form.Close()}}
}
# Universal installer additions. No global PATH changes; refresh this process only.
function Refresh-ProcessPath {
$machine=[Environment]::GetEnvironmentVariable('Path','Machine')
$user=[Environment]::GetEnvironmentVariable('Path','User')
$extra=@((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links'),(Join-Path $env:USERPROFILE '.local\bin'),(Join-Path $env:ProgramFiles 'Git\cmd'),(Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd'))
$env:Path=(@(((@($env:Path,$machine,$user)+$extra) -join ';') -split ';' | Where-Object {$_} | Select-Object -Unique) -join ';')
}
function Try-Exe([string]$name) {try{return Find-Exe $name}catch{return $null}}
function Get-VsTools {
$v=Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if(-not (Test-Path -LiteralPath $v -PathType Leaf)){return $null}
$result=Run-External $v @('-latest','-products','*','-requires','Microsoft.VisualStudio.Component.VC.Tools.x86.x64','-property','installationPath') $env:TEMP -Quiet -AllowFailure
if($result.Code -eq 0){return ($result.Out|Select-Object -First 1)}
return $null
}
function Get-WindowsSdk {
$prop=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots' -ErrorAction SilentlyContinue
$root=$null;if($prop){$root=$prop.KitsRoot10}
if(-not $root){$root=Join-Path ${env:ProgramFiles(x86)} 'Windows Kits\10'}
$inc=Join-Path $root 'Include'
if(Test-Path -LiteralPath $inc){return (Get-ChildItem -LiteralPath $inc -Directory | Where-Object {(Test-Path -LiteralPath (Join-Path $_.FullName 'um\Windows.h')) -and (Test-Path -LiteralPath (Join-Path $_.FullName 'ucrt\stdio.h'))} | Sort-Object Name -Descending | Select-Object -First 1 -ExpandProperty Name)}
return $null
}
function Get-VcRuntime {
$v=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64' -ErrorAction SilentlyContinue
if($v -and $v.Installed -eq 1){return $v.Version};return $null
}
function Get-CudaToolkit {
$base=Join-Path $env:ProgramFiles 'NVIDIA GPU Computing Toolkit\CUDA'
if(Test-Path -LiteralPath $base){return (@(Get-ChildItem -LiteralPath $base -Directory | Where-Object {Test-Path -LiteralPath (Join-Path $_.FullName 'bin\nvcc.exe')} | Select-Object -ExpandProperty Name) -join ', ')}
return $null
}
function Get-LinkShell {
foreach($base in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall')){
foreach($item in @(Get-ItemProperty -Path ($base+'\*') -ErrorAction SilentlyContinue)){
if($item.DisplayName -like '*Link Shell Extension*'){return ('Установлено '+$item.DisplayVersion)}
}
};return $null
}
function Install-LinkShell {
if(Get-LinkShell){Log 'Link Shell Extension уже установлено.';$script:skip++;return}
if(-not (Ask 'Установить Link Shell Extension через WinGet? Может потребоваться UAC и перезапуск проводника.')){return}
if(-not (Try-Exe 'winget')){Open-Official 'https://schinagl.priv.at/nt/hardlinkshellext/linkshellextension.html';Log 'WinGet отсутствует; открыт официальный сайт.';$script:skip++;return}
Install-SystemPackage 'HermannSchinagl.LinkShellExtension';if(-not (Get-LinkShell)){Log 'WinGet завершился успешно, регистрация LSE пока не подтверждена.';$script:skip++;return};$script:ok++
}
# Cache maintenance: fixed per-user cache locations only. Never clean model caches,
# package environments, arbitrary TEMP contents, Python installations or build folders.
function New-CacheTarget([string]$name,[string]$path,[string]$kind,[bool]$selected=$false){
if(-not $path -or -not [IO.Path]::IsPathRooted($path)){return}
try{
$path=[IO.Path]::GetFullPath($path)
if(-not [IO.Directory]::Exists($path)){return}
Assert-PlainPath $path
if($kind -eq 'uv'){
# A uv cache is identified by its standard cache marker; don't guess at other folders.
$tag=Join-Path $path 'CACHEDIR.TAG'
if(-not [IO.File]::Exists($tag)){Log ('uv: нет маркера кэша, пропущено: '+$path);return}
Assert-PlainPath $tag
if(-not ([IO.File]::ReadAllText($tag).StartsWith('Signature: 8a477f597d28d172789f06886806bc55'))){Log ('uv: неизвестный маркер, пропущено: '+$path);return}
}
if($kind -eq 'pip'){
$found=$false
foreach($name2 in @('http','http-v2','wheels')){if([IO.Directory]::Exists((Join-Path $path $name2))){$found=$true}}
if(-not $found){return}
}
[pscustomobject]@{Name=$name;Path=$path;Kind=$kind;Selected=$selected}
}catch{Log ('Кэш пропущен: '+$path+' — '+$_.Exception.Message)}
}
function Get-CacheTargets {
$items=@(
if($env:LOCALAPPDATA){
New-CacheTarget 'uv — пакеты' (Join-Path $env:LOCALAPPDATA 'uv\cache') 'uv' $true
New-CacheTarget 'pip — загрузки и wheels' (Join-Path $env:LOCALAPPDATA 'pip\Cache') 'pip' $true
New-CacheTarget 'PyTorch — C++/CUDA extensions' (Join-Path $env:LOCALAPPDATA 'torch_extensions\torch_extensions\Cache') 'tree'
New-CacheTarget 'NVIDIA — DXCache' (Join-Path $env:LOCALAPPDATA 'NVIDIA\DXCache') 'tree'
New-CacheTarget 'NVIDIA — GLCache' (Join-Path $env:LOCALAPPDATA 'NVIDIA\GLCache') 'tree'
New-CacheTarget 'NVIDIA — ComputeCache' (Join-Path $env:LOCALAPPDATA 'NVIDIA\ComputeCache') 'tree'
New-CacheTarget 'Windows — DirectX shader cache' (Join-Path $env:LOCALAPPDATA 'D3DSCache') 'tree'
}
if($env:APPDATA){New-CacheTarget 'CUDA — JIT ComputeCache' (Join-Path $env:APPDATA 'NVIDIA\ComputeCache') 'tree'}
if($env:USERPROFILE){New-CacheTarget 'Triton — скомпилированные ядра' (Join-Path $env:USERPROFILE '.triton\cache') 'tree'}
if($env:TEMP){
New-CacheTarget 'PyTorch — C++/CUDA extensions (TEMP)' (Join-Path $env:TEMP 'torch_extensions') 'tree'
if($env:USERNAME -and $env:USERNAME -notmatch '[\\/:*?"<>|]' -and $env:USERNAME -notin @('.','..')){
New-CacheTarget 'PyTorch — TorchInductor' (Join-Path $env:TEMP ('torchinductor_'+$env:USERNAME)) 'tree'
}
}
)
# Report overrides, but do not recursively erase paths supplied by arbitrary environment variables.
foreach($var in @('UV_CACHE_DIR','PIP_CACHE_DIR','TRITON_CACHE_DIR','TRITON_HOME','TORCHINDUCTOR_CACHE_DIR','TORCH_EXTENSIONS_DIR','CUDA_CACHE_PATH')){
$v=[Environment]::GetEnvironmentVariable($var)
if($v -and -not @($items | Where-Object {$_.Path -ieq $v}).Count){Log ("$var = $v (нестандартный путь: автоматически не очищается)")}
}
$seen=@{}
foreach($item in $items){if(-not $seen.ContainsKey($item.Path)){$seen[$item.Path]=$true;$item}}
}
# Read-only cache measurement; never follow reparse points or inspect venv contents.
function Format-CacheSize([long]$bytes){
if($bytes -ge 1TB){return ('{0:N2} ТБ' -f ($bytes/1TB))}
if($bytes -ge 1GB){return ('{0:N2} ГБ' -f ($bytes/1GB))}
if($bytes -ge 1MB){return ('{0:N2} МБ' -f ($bytes/1MB))}
if($bytes -ge 1KB){return ('{0:N2} КБ' -f ($bytes/1KB))}
return ("$bytes Б")
}
function Get-CacheSize($item){
$result=[pscustomobject]@{Bytes=[long]0;Incomplete=$false}
$roots=if($item.Kind -eq 'pip'){@('http','http-v2','wheels')|ForEach-Object {Join-Path $item.Path $_}}else{@($item.Path)}
$pending=New-Object 'System.Collections.Generic.Stack[string]'
foreach($r in $roots){if([IO.Directory]::Exists($r)){$pending.Push($r)}}
$count=0
while($pending.Count -gt 0){
Check-Cancel
$dir=$pending.Pop()
try{
Assert-PlainPath $dir
if([IO.File]::Exists((Join-Path $dir 'pyvenv.cfg'))){$result.Incomplete=$true;continue}
foreach($entry in (Get-ChildItem -LiteralPath $dir -Force -ErrorAction Stop)){
$count++
if(($count % 128) -eq 0){[Windows.Forms.Application]::DoEvents();Check-Cancel}
if($entry.Attributes -band [IO.FileAttributes]::ReparsePoint){$result.Incomplete=$true;continue}
if($entry.PSIsContainer){$pending.Push($entry.FullName)}else{$result.Bytes+=[long]$entry.Length}
}
}catch{Check-Cancel;$result.Incomplete=$true}
}
return $result
}
function Format-CacheMeasure($measure){
$prefix=if($measure.Incomplete){'не менее '}else{''}
return ($prefix+(Format-CacheSize $measure.Bytes))
}
function Test-CacheLocked($exception){
# Only Windows sharing/lock violations, not permission errors or other I/O failures.
while($null -ne $exception){
if($exception -is [IO.IOException] -and (($exception.HResult -band 65535) -in @(32,33))){return $true}
$exception=$exception.InnerException
}
return $false
}
function Get-CacheDriveSpace($items){
$space=@{}
foreach($item in $items){
try{
$root=[IO.Path]::GetPathRoot([string]$item.Path)
if($root -notmatch '^[A-Za-z]:\\$' -or $space.ContainsKey($root)){continue}
$drive=New-Object IO.DriveInfo -ArgumentList $root
if($drive.IsReady){$space[$root]=[long]$drive.TotalFreeSpace}
}catch{Log ('Не удалось измерить свободное место: '+$item.Path)}
}
return $space
}
function Clear-CacheTree([string]$path,[bool]$keepRoot=$true,$stats){
# Do not follow junctions/symlinks, including links inside a cache. Don't force
# attributes on hardlinked files and never recursively delete an entire unknown tree.
Check-Cancel
Assert-PlainPath $path
if(-not [IO.Directory]::Exists($path)){return}
if([IO.File]::Exists((Join-Path $path 'pyvenv.cfg'))){$script:bad++;Log ('Пропущено виртуальное окружение: '+$path);return}
foreach($entry in @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop)){
Check-Cancel
[Windows.Forms.Application]::DoEvents()
if($entry.Attributes -band [IO.FileAttributes]::ReparsePoint){$script:skip++;Log ('Пропущена ссылка: '+$entry.FullName);continue}
try{
if($entry.PSIsContainer){Clear-CacheTree $entry.FullName $false $stats}else{
# Recheck immediately before the operation.
Assert-PlainPath $entry.FullName
[IO.File]::Delete($entry.FullName)
}
}catch{
Check-Cancel
if(Test-CacheLocked $_.Exception){$stats.Locked++;$script:skip++}
else{$script:bad++;Log ('Не удалено: '+$entry.FullName+' — '+$_.Exception.Message)}
}
}
if(-not $keepRoot){
Check-Cancel
Assert-PlainPath $path
if(@(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop).Count -eq 0){
try{[IO.Directory]::Delete($path,$false)}catch{
Check-Cancel
if(Test-CacheLocked $_.Exception){$stats.Locked++;$script:skip++}else{throw}
}
}
}
}
function Clear-SelectedCache($item){
$path=[string]$item.Path
Check-Cancel
Assert-PlainPath $path
if(-not [IO.Directory]::Exists($path)){$script:skip++;Log ('Уже отсутствует: '+$path);return}
Log ('--- '+$item.Name+': '+$path)
$badBefore=$script:bad;$skipBefore=$script:skip
$stats=[pscustomobject]@{Locked=0}
switch([string]$item.Kind){
'uv' {
$uv=Try-Exe 'uv'
if(-not $uv){$script:skip++;Log 'uv.exe не найден. Кэш вручную не удаляется.';return}
if($env:UV_LINK_MODE -ieq 'symlink' -or $env:UV_PREVIEW_FEATURES -match 'centralized-project-envs'){$script:skip++;Log 'uv: обнаружен режим зависимых от кэша окружений; очистка пропущена.';return}
if(@(Get-ChildItem -LiteralPath $path -Force -Directory | Where-Object {$_.Name -like 'environments-v*' -or $_.Name -like 'project-env*'}).Count){$script:skip++;Log 'uv: в кэше могут находиться централизованные окружения; очистка пропущена.';return}
if(-not (New-CacheTarget 'uv' $path 'uv')){$script:skip++;return}
# Use uv's own lock-aware cleaner. No --force.
[void](Run-External $uv @('--no-config','--cache-dir',$path,'cache','clean') $env:TEMP)
}
'pip' {
# Equivalent scope to pip cache purge (HTTP and wheel caches). Works without pip
# installed in the active environment and leaves other cache-root files untouched.
foreach($part in @('http','http-v2','wheels')){
$sub=Join-Path $path $part
if([IO.Directory]::Exists($sub)){Clear-CacheTree $sub $false $stats}
}
}
'tree' {Clear-CacheTree $path $true $stats}
default {throw 'Неизвестный тип кэша.'}
}
if($stats.Locked -gt 0){Log ('Пропущено занятых файлов/папок: '+$stats.Locked)}
if($script:bad -eq $badBefore -and $script:skip -eq $skipBefore){$script:ok++;Log ('Очищено: '+$path)}else{Log ('Частичная очистка: '+$path)}
}
function Show-CacheCleanup {
Refresh-ProcessPath
$items=@(Get-CacheTargets)
if(-not $items.Count){Log 'Стандартные папки кэша не найдены.';[void][Windows.Forms.MessageBox]::Show($form,'Стандартные папки кэша не найдены.','Очистка кэша','OK','Information');$script:skip++;return}
Log 'Измерение размеров найденных кэшей...'
$status.Text='Измерение размеров кэшей...'
foreach($item in $items){
[Windows.Forms.Application]::DoEvents();Check-Cancel
$item | Add-Member -NotePropertyName Measure -NotePropertyValue (Get-CacheSize $item)
Log ($item.Name+': '+(Format-CacheMeasure $item.Measure))
}
$d=New-Object Windows.Forms.Form
$d.Text='Очистка кэша';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(900,480);$d.MinimumSize=New-Object Drawing.Size(916,519);$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$info=New-Object Windows.Forms.Label
$info.Text="Выберите кэши для удаления. Закройте Forge, ComfyUI, приложения и установщики пакетов.`nКэши компиляции создаются повторно; первый запуск может быть медленнее."; $info.SetBounds(14,12,872,52);$info.Anchor='Top,Left,Right';$d.Controls.Add($info)
$list=New-Object Windows.Forms.CheckedListBox
$list.SetBounds(14,69,872,318);$list.Anchor='Top,Bottom,Left,Right';$list.CheckOnClick=$true;$list.HorizontalScrollbar=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
foreach($item in $items){[void]$list.Items.Add(((Format-CacheMeasure $item.Measure)+' | '+$item.Name+' — '+$item.Path),[bool]$item.Selected)}
$note=New-Object Windows.Forms.Label
$note.Text='Размеры файлов (не точное место на диске). Модели и venv не удаляются. Удаление без корзины.';$note.SetBounds(14,393,872,28);$note.Anchor='Bottom,Left,Right';$d.Controls.Add($note)
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одного';$all.SetBounds(14,432,170,34);$all.Anchor='Bottom,Left';$d.Controls.Add($all)
$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$yes=New-Object Windows.Forms.Button;$yes.Text='Очистить выбранные';$yes.SetBounds(526,432,210,34);$yes.Anchor='Bottom,Right';$yes.DialogResult='OK';$d.Controls.Add($yes)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(746,432,140,34);$no.Anchor='Bottom,Right';$no.DialogResult='Cancel';$d.Controls.Add($no);$d.CancelButton=$no
$chosen=@()
try{if($d.ShowDialog($form) -eq 'OK'){$chosen=@(foreach($i in $list.CheckedIndices){$items[$i]})}}finally{$d.Dispose()}
if(-not $chosen.Count){return}
$summary=($chosen|ForEach-Object {$_.Name+' ('+(Format-CacheMeasure $_.Measure)+'): '+$_.Path}) -join "`n"
if(-not (Ask ("Удалить выбранные кэши без корзины?`n`n"+$summary+"`n`nЗакройте приложения и установщики пакетов. Повторная загрузка и компиляция займут время."))){return}
if(@($chosen|Where-Object {$_.Kind -eq 'uv'}).Count){
if(-not (Ask "Очистка uv безопасна для обычных окружений (копии/жёсткие ссылки), но может повредить окружения с UV_LINK_MODE=symlink или централизованные окружения, а временные uvx-окружения будут созданы заново.`n`nУверены, что можно очистить кэш uv?")){
$chosen=@($chosen|Where-Object {$_.Kind -ne 'uv'});$script:skip++;Log 'Очистка uv отменена.'
}
}
if(-not $chosen.Count){return}
$driveBefore=Get-CacheDriveSpace $chosen
$totalRemoved=[long]0;$unknown=0;$completed=0
try{
foreach($item in $chosen){
Check-Cancel
$status.Text='Очистка: '+$item.Name
$before=Get-CacheSize $item
try{Clear-SelectedCache $item}catch{Check-Cancel;$script:bad++;Log ('Ошибка очистки '+$item.Path+': '+$_.Exception.Message)}
Check-Cancel
$after=Get-CacheSize $item
$completed++
if($before.Incomplete -or $after.Incomplete){
$unknown++;Log ('Размер удалённых данных не определён полностью: '+$item.Name)
}else{
$removed=[long][Math]::Max([long]0,($before.Bytes-$after.Bytes))
$totalRemoved+=$removed
Log ('Уменьшение размера кэша: '+(Format-CacheSize $removed)+'; осталось: '+(Format-CacheSize $after.Bytes))
}
}
}finally{
$summaryText='Уменьшение размера измеренных кэшей: '+(Format-CacheSize $totalRemoved)
if($unknown -gt 0){$summaryText+="`nКэшей с неполным измерением: $unknown"}
if($completed -lt $chosen.Count){$summaryText+="`nИзмерение завершено для $completed из $($chosen.Count) кэшей."}
$driveAfter=Get-CacheDriveSpace $chosen
$net=[long]0;$measured=0
foreach($root in @($driveBefore.Keys | Sort-Object)){
if($driveAfter.ContainsKey($root)){
$delta=[long]($driveAfter[$root]-$driveBefore[$root]);$net+=$delta;$measured++
$sign=if($delta -lt 0){'-'}else{'+'}
$summaryText+="`nСвободное место ${root}: $sign"+(Format-CacheSize ([Math]::Abs($delta)))
}
}
if($measured -gt 0){
$sign=if($net -lt 0){'-'}else{'+'}
$summaryText+="`nИтого изменение свободного места: $sign"+(Format-CacheSize ([Math]::Abs($net)))
$summaryText+="`nПоказатель учитывает также активность других программ и жёсткие ссылки."
}
$summaryText+="`nОшибок: $script:bad | Пропущено: $script:skip"
foreach($line in ($summaryText -split "`n")){Log $line}
if(-not $script:cancel){[void][Windows.Forms.MessageBox]::Show($form,$summaryText,'Итог очистки кэша','OK','Information')}
}
}
function Show-System {
Refresh-ProcessPath
$git=Try-Exe 'git';$uv=Try-Exe 'uv';$winget=Try-Exe 'winget'
$vs=Get-VsTools;$sdk=Get-WindowsSdk;$vc=Get-VcRuntime;$cuda=Get-CudaToolkit
$vals=@($winget,$git,$uv,$vc,$vs,$sdk,$cuda,(Get-LinkShell))
for($i=0;$i -lt $vals.Count;$i++){
$sysLabels[$i].Text=if($vals[$i]){[string]$vals[$i]}else{'Не найдено'}
$sysLabels[$i].ForeColor=if($vals[$i]){[Drawing.Color]::FromArgb(144,213,160)}else{$muted}
Log ($sysNames[$i]+': '+$sysLabels[$i].Text)
}
$gpu=Try-Exe 'nvidia-smi'
if(-not $gpu){$p=Join-Path $env:SystemRoot 'System32\nvidia-smi.exe';if(Test-Path -LiteralPath $p){$gpu=$p}}
if($gpu){[void](Run-External $gpu @('--query-gpu=name,driver_version','--format=csv,noheader') $env:TEMP -AllowFailure)}else{Log 'nvidia-smi не найден. Установите драйвер NVIDIA с официального сайта, если используете NVIDIA.'}
}
function Open-Official([string]$url){[void](Start-Process $url)}
function Install-SystemPackage([string]$id,[string[]]$extra=@()) {
$winget=Try-Exe 'winget'
if(-not $winget){throw 'WinGet не найден. Установите App Installer через Microsoft Store либо воспользуйтесь официальными ссылками на вкладке Система.'}
$args2=@('install','--id',$id,'--exact','--source','winget','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')+$extra
Log ('Установка системного компонента: '+$id+'. Может потребоваться подтверждение UAC; системный установщик не прерываем.')
$stop.Enabled=$false
try{$result=Run-External $winget $args2 $env:TEMP -AllowFailure}finally{$stop.Enabled=$true}
if($result.Code -ne 0){throw "WinGet: код $($result.Code). Проверьте журнал, возможную необходимость перезагрузки и окно установщика."}
Refresh-ProcessPath
}
function Ensure-Basics {
Refresh-ProcessPath
$missing=@();if(-not (Try-Exe 'git')){$missing+='Git'};if(-not (Try-Exe 'uv')){$missing+='uv'};if(-not (Get-VcRuntime)){$missing+='Visual C++ Redistributable x64'}
if(-not $missing.Count){return $true}
if(-not (Ask ('Не хватает: '+($missing -join ', ')+".`nУстановить через WinGet? Потребуются интернет и, возможно, UAC."))){Log 'Подготовка системы отменена.';return $false}
if($missing -contains 'Visual C++ Redistributable x64'){Install-SystemPackage 'Microsoft.VCRedist.2015+.x64';if(-not (Get-VcRuntime)){throw 'VC++ Runtime не обнаружен после установки. Проверьте необходимость перезагрузки.'}}
if($missing -contains 'Git'){Install-SystemPackage 'Git.Git';[void](Find-Exe 'git')}
if($missing -contains 'uv'){Install-SystemPackage 'astral-sh.uv';[void](Find-Exe 'uv')}
return $true
}
function Install-Compiler {
if((Get-VsTools) -and (Get-WindowsSdk)){Log 'MSVC x64/x86 и Windows SDK уже найдены.';return}
if(-not (Ask 'Установить Visual Studio Build Tools 2022 с C++ и рекомендуемым Windows SDK? Загрузка может занять несколько ГБ.')){return}
if(Get-VsTools){Log 'MSVC уже установлен, но SDK не обнаружен. Добавьте Windows SDK через Visual Studio Installer (Modify).';Open-Official 'https://visualstudio.microsoft.com/downloads/';return}
Install-SystemPackage 'Microsoft.VisualStudio.2022.BuildTools' @('--override','--wait --passive --norestart --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended')
if(-not (Get-VsTools) -or -not (Get-WindowsSdk)){throw 'Не удалось подтвердить наличие MSVC и Windows SDK. Проверьте Visual Studio Installer и необходимость перезапуска.'}
$script:ok++
}
function Install-CudaToolkit {
$v=$sysCudaVersion.Text.Trim()
if($v -and $v -notmatch '^\d+\.\d+(\.\d+)?$'){throw 'Версия CUDA Toolkit должна быть в формате 13.3 или 13.3.0.'}
if(-not (Ask "Установить NVIDIA CUDA Toolkit через WinGet?`nВерсия: $(if($v){$v}else{'доступная в WinGet'}).`nЭто отдельный SDK, не версия PyTorch. Установщик NVIDIA может предложить дополнительные компоненты/драйвер.")){return}
$more=@();if($v){$more=@('--version',$v)}
Install-SystemPackage 'Nvidia.CUDA' $more
if(-not (Get-CudaToolkit)){throw 'nvcc не найден после установки. Проверьте установщик CUDA и необходимость перезапуска.'};Log ('Найденные CUDA Toolkit: '+(Get-CudaToolkit));$script:ok++
}
function Forge-Root {
$r=Resolve-Forge $forgePath.Text
if(-not $r){throw 'Укажите корневую папку Forge с launch.py и modules_forge.'}
Register-Install $r (Get-ForgeKind $r);return $r
}
function Forge-Python([string]$r){$e=Get-ActiveEnvironment $r $false;if(-not $e){throw 'В этой сборке не найдено подтверждённое окружение venv.'};return $e.Python}
function Forge-Profile {
switch($forgeType.SelectedIndex){
0 {return @{Repo='https://github.com/Haoming02/sd-webui-forge-classic.git';Branch='neo';Uv=$true;Name='Forge Neo'}}
1 {return @{Repo='https://github.com/Haoming02/sd-webui-forge-classic.git';Branch='classic';Uv=$true;Name='Forge Classic'}}
2 {return @{Repo='https://github.com/lllyasviel/stable-diffusion-webui-forge.git';Branch='main';Uv=$false;Name='Forge original'}}
3 {return @{Repo='https://github.com/Haoming02/sd-webui-forge-classic.git';Branch='torch';Uv=$true;Name='Forge Neo (torch)'}}
default {throw 'Выберите вариант Forge.'}
}
}
function Existing-ForgeProfile([string]$r){
switch(Get-ForgeKind $r){
'Forge Neo'{return @{Uv=$true;Name='Forge Neo'}}
'Forge Classic'{return @{Uv=$true;Name='Forge Classic'}}
'Forge Neo (torch)'{return @{Uv=$true;Name='Forge Neo (torch)'}}
'Forge original'{return @{Uv=$false;Name='Forge original'}}
default {throw 'Не удалось надёжно определить ветку Forge из Git. Автоматическая подготовка и создание BAT для неизвестной сборки отключены.'}
}
}
function Forge-TorchConfig {
if($forgeTorch.SelectedIndex -eq 0){return $null} # Resolved from the selected checkout after clone.
$cuda=$forgeCuda.Text.Trim().ToLowerInvariant();$v=$forgeTorchVersion.Text.Trim().ToLowerInvariant();$nightly=$forgeTorch.SelectedIndex -eq 2
if($cuda -notmatch '^(cpu|cu[0-9]{2,4})$'){throw 'CUDA: укажите cuXXX или cpu.'}
if($v -and ($v -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cpu|cu[0-9]{2,4}))?$' -or ($v.Contains('+') -and $v.Split('+')[1] -ne $cuda) -or ($nightly -ne ($v -match '\.dev\d+')))){throw 'Версия PyTorch не соответствует выбранному каналу или CUDA.'}
$channel=if($nightly){'nightly/'}else{''};$pre=if($nightly){'allow'}else{'disallow'};$pack=if($v){'torch=='+$v}else{'torch'}
return @{Index=('https://download.pytorch.org/whl/'+$channel+$cuda);Pre=$pre;Torch=$pack;Cuda=$cuda}
}
function Get-StockForgeTorch([string]$r){
$file=Join-Path $r 'modules\launch_utils.py'
if(-not [IO.File]::Exists($file)){throw 'Не найден launch_utils.py; штатный PyTorch не определён.'}
$code=[IO.File]::ReadAllText($file)
$index=[regex]::Match($code,'(?m)^\s*torch_index_url\s*=.*?https://download\.pytorch\.org/whl/(?:nightly/)?(cu\d{2,4}|cpu)')
$line=[regex]::Match($code,'(?m)^\s*torch_command\s*=.*?pip install\s+torch==([^\s"'']+)\s+torchvision==([^\s"'']+)')
if(-not $index.Success -or -not $line.Success){throw 'Не удалось прочитать штатные версии PyTorch из исходников выбранной версии Forge. Выберите Stable или Nightly вручную.'}
$cuda=$index.Groups[1].Value;$tv=$line.Groups[1].Value;$vv=$line.Groups[2].Value
if($tv -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cu\d{2,4}|cpu))?$' -or $vv -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cu\d{2,4}|cpu))?$'){throw 'Неподдерживаемый формат штатных версий PyTorch. Выберите канал вручную.'}
$nightly=$tv -match '\.dev\d+';$channel=if($nightly){'nightly/'}else{''};$pre=if($nightly){'allow'}else{'disallow'}
Log "Штатный PyTorch из исходников: torch $tv, torchvision $vv, $cuda. Устанавливает ShaDar."
return @{Index=('https://download.pytorch.org/whl/'+$channel+$cuda);Pre=$pre;Torch=('torch=='+$tv);Vision=('torchvision=='+$vv);Cuda=$cuda;Stock=$true}
}
function Get-ForgeTorchPackages($cfg){
$vision=if($cfg.Vision){$cfg.Vision}else{'torchvision'}
return @($cfg.Torch,$vision,'torchaudio')
}
function Install-ForgeTorch([string]$r,[string]$py,$cfg,[string[]]$pins=@()){
if(-not $cfg){
$existing=Get-Packages $py $r
if($existing.ContainsKey('torch') -and $existing.ContainsKey('torchvision')){Log ('Штатный режим: существующий PyTorch сохранён: '+$existing['torch']);return}
$cfg=Get-StockForgeTorch $r
};$uv=Find-Exe 'uv'
if(-not $pins.Count){$v=Run-External $py @('--version') $r -Quiet;if(($v.Out -join '') -notmatch 'Python (3\.\d+\.\d+)'){throw 'Не определена версия Python.'};$pv=$Matches[1];$pins=@(Resolve-TorchSelection $uv $pv $cfg.Index $cfg.Pre (Get-ForgeTorchPackages $cfg) $r)}
$args2=@('--no-config','pip','install','--python',$py,'--index-url',$cfg.Index,'--prerelease',$cfg.Pre,'--no-build','--no-progress')+@($pins)
Install-SelectedTorch $r $py $cfg.Index $cfg.Pre $pins $args2
Assert-TorchSelection $r $py $pins
$installed=Get-Packages $py $r
if(-not $installed.ContainsKey('torch') -or ($cfg.Cuda -ne 'cpu' -and $installed['torch'] -notlike ('*+'+$cfg.Cuda)) -or ($cfg.Cuda -eq 'cpu' -and $installed['torch'] -match '\+cu\d+$')){throw 'Установленный PyTorch не соответствует выбранному индексу.'}
Log ('PyTorch = '+$installed['torch']+'. Штатный launch.py может предъявить дополнительные требования.')
}
function Prepare-OriginalForge([string]$r,[string]$py){
# pip >=25.3 supports dedicated isolated-build constraints; never change global pip.
$bootstrap=@('pip==25.3','setuptools==80.9.0','wheel','numpy<2')
if($script:packageManager -eq 'pip'){
Ensure-LocalPip $r $py
[void](Run-Pip $r $py (@('install','--index-url','https://pypi.org/simple','--only-binary',':all:')+$bootstrap))
}else{
[void](Run-External (Find-Exe 'uv') (@('--no-config','pip','install','--python',$py,'--no-build','--index-url','https://pypi.org/simple','--no-progress')+$bootstrap) $r)
}
[IO.File]::WriteAllText((Join-Path $r 'ShaDar-build-constraints.txt'),"setuptools==80.9.0`n",[Text.Encoding]::ASCII)
[IO.File]::WriteAllText((Join-Path $r 'ShaDar-runtime-constraints.txt'),"numpy<2`n",[Text.Encoding]::ASCII)
Log 'Forge original: подготовлены локальные ограничения setuptools и NumPy.'
}
function Test-ForgeClip([string]$r,[string]$py){
if(-not $py -or -not [IO.File]::Exists($py)){return $false}
$res=Run-External $py @('-I','-c','import clip; assert callable(clip.load) and callable(clip.tokenize)') $r -Quiet -AllowFailure
return ($res.Code -eq 0)
}
function Get-ForgeRequirements([string]$r){
$req=Join-Path $r 'requirements_versions.txt'
if(-not [IO.File]::Exists($req)){$req=Join-Path $r 'requirements.txt'}
if(-not [IO.File]::Exists($req)){throw 'Не найден файл requirements Forge.'}
return $req
}
function Install-OriginalClip([string]$r,[string]$py){
if(Test-ForgeClip $r $py){Log 'CLIP уже установлен.';return}
$code=[IO.File]::ReadAllText((Join-Path $r 'modules\launch_utils.py'))
$match=[regex]::Match($code,'https://github\.com/openai/CLIP/archive/([0-9a-f]{40})\.zip')
if(-not $match.Success){throw 'Не удалось определить точный коммит CLIP из исходников. Автоматически неизвестную версию не подменяю.'}
$commit=$match.Groups[1].Value
$urls=@($match.Value,('https://codeload.github.com/openai/CLIP/zip/'+$commit),('git+https://github.com/openai/CLIP.git@'+$commit))
# Dependencies of CLIP use the selected package manager; no-build-isolation
# avoids incompatible newer setuptools inside a temporary build environment.
foreach($url in $urls){
Check-Cancel
Log ('CLIP: '+$url)
if($script:packageManager -eq 'pip'){
$success=Install-PipProtected $r $py @($url) -AllowSource -NoIsolation -AllowFailure
}else{
$before=Get-Packages $py $r;$protected=Protected-Snapshot $before
$tmp=Join-Path ([IO.Path]::GetTempPath()) ('shadar-clip-'+[Guid]::NewGuid().ToString('N')+'.txt')
try{
$lines=@(foreach($n in $protected.Keys){"$n===$($protected[$n])"})
[IO.File]::WriteAllLines($tmp,[string[]]$lines,$utf8)
$uv=Find-Exe 'uv'
$args2=@('--no-config','pip','install','--python',$py,'--constraint',$tmp,'--no-build-isolation','--only-binary','torch','--only-binary','torchvision','--only-binary','torchaudio','--no-progress',$url)
$plan=Run-External $uv ($args2+@('--dry-run')) $r -AllowFailure
$success=$false
if($plan.Code -eq 0){
Assert-Plan $plan $protected
$res=Run-External $uv $args2 $r -AllowFailure
$after=Get-Packages $py $r
foreach($n in $protected.Keys){if(-not $after.ContainsKey($n) -or $after[$n] -cne $protected[$n]){$script:unsafeChange=$true;throw "Версия $n изменилась."}}
$success=($res.Code -eq 0)
}
}finally{Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}
}
if($success -and (Test-ForgeClip $r $py)){Log 'CLIP установлен; импорт подтверждён.';return}
}
throw 'CLIP не удалось установить ни из одного источника. Репозиторий и venv сохранены; повторите «Продолжить установку».'
}
function Complete-Forge([string]$r,[bool]$useUv,[bool]$installClip=$true){
$py=Forge-Python $r
# Use chosen manager for actual core requirements, including Neo and Classic.
$req=Get-ForgeRequirements $r
Install-Requirements $r $py $req
if($useUv){Log 'Зависимости ядра подготовлены. Neo / Classic: дополнительные шаги штатного установщика выполняются при запуске.';return $true}
if(-not $installClip -and -not (Test-ForgeClip $r $py)){
Log 'CLIP пропущен по выбору пользователя. Остальные requirements установлены. Штатный launch.py отложен, чтобы он не попытался установить CLIP автоматически.'
$script:skip++
return $false
}
Install-OriginalClip $r $py
$launchCode=[IO.File]::ReadAllText((Join-Path $r 'modules\launch_utils.py'))
if($launchCode -notmatch '--exit'){Log 'Эта версия не подтверждает режим --exit. Остальные штатные шаги будут выполнены при запуске.';return $true}
# pip splits constraint environment values on whitespace even inside quotes.
# Use filenames relative to the Forge working directory (which Run-External sets).
$before=Protected-Snapshot (Get-Packages $py $r)
$constraintName='ShaDar-native-'+[Guid]::NewGuid().ToString('N')+'.txt'
$constraintPath=Join-Path $r $constraintName
try{
$lines=@('numpy<2')+@(foreach($n in $before.Keys){"$n===$($before[$n])"})
[IO.File]::WriteAllLines($constraintPath,[string[]]$lines,$utf8)
$envMap=@{PIP_BUILD_CONSTRAINT='ShaDar-build-constraints.txt';PIP_CONSTRAINT=$constraintName;COMMANDLINE_ARGS=''}
$result=Run-External $py @('launch.py','--exit') $r -ExtraEnvironment $envMap -AllowFailure
$after=Get-Packages $py $r
foreach($n in $before.Keys){if(-not $after.ContainsKey($n) -or $after[$n] -cne $before[$n]){$script:unsafeChange=$true;throw "Штатный запуск изменил $n."}}
if($result.Code -ne 0){throw 'Штатная подготовка Forge не завершилась; смотрите журнал.'}
}finally{Remove-Item -LiteralPath $constraintPath -Force -ErrorAction SilentlyContinue}
[void](Run-External $py @('-c','import torch, numpy, clip; print(torch.__version__, torch.cuda.is_available(), numpy.__version__)') $r)
Log 'Штатная подготовка завершилась; импорт torch, numpy и clip прошёл. Полный запуск WebUI ещё не проверен.'
return $true
}
function Resume-Forge {
$r=Forge-Root;$cfg=Existing-ForgeProfile $r;$tc=Forge-TorchConfig
$installClip=$true
$existing=Get-ActiveEnvironment $r $false
if(-not $cfg.Uv -and (-not $existing -or -not (Test-ForgeClip $r $existing.Python))){
$installClip=Ask 'Установить CLIP для Forge Original? Нет — пропустить CLIP, установить остальные зависимости и вернуться к CLIP позже через «Продолжить установку».'
}
if(-not (Choose-PackageManager)){return}
if(-not (Ask "Продолжить установку $($cfg.Name) в $r?`nЗакройте Forge. Не удаляем репозиторий и не пересоздаём существующий venv. Штатный установщик может менять зависимости.$(if($tc){' Вы выбрали ручную установку PyTorch.'})")){return}
if(-not (Ensure-Basics)){return};$existing=Get-ActiveEnvironment $r $false;$pins=@()
if(-not $existing){
$pv=$forgePy.Text.Trim();if($pv -notmatch '^3\.(10|11|12|13|14|15)(\.\d+)?$'){throw 'Укажите корректную версию Python.'}
if(Test-Path -LiteralPath (Join-Path $r 'venv')){throw 'Папка venv уже существует, но Python не найден. Не перезаписываю повреждённое окружение.'}
$uv=Find-Exe 'uv';if(-not $tc){$tc=Get-StockForgeTorch $r};$pins=@(Resolve-TorchSelection $uv $pv $tc.Index $tc.Pre (Get-ForgeTorchPackages $tc) $r)
[void](Run-External $uv @('--no-config','venv','--python',$pv,'--seed',(Join-Path $r 'venv')) $r)
};$py=Forge-Python $r
if(-not $cfg.Uv){Prepare-OriginalForge $r $py}
Install-ForgeTorch $r $py $tc $pins
$ready=Complete-Forge $r $cfg.Uv $installClip;$script:ok++
$launcherMade=Make-ForgeLauncher $r $cfg.Uv -PackageManager $script:packageManager
if(-not $launcherMade){Log 'BAT не изменён; установка зависимостей завершена.'}
if($ready -and (Ask 'Запустить Forge в отдельной консоли? Дождитесь сообщения о готовности WebUI.')){Open-ForgeLauncher $r}
}

function Make-ForgeLauncher([string]$r,[bool]$useUv,[switch]$Confirmed,[switch]$ExactArguments,[string]$PackageManager='') {
$file=Join-Path $r 'Start-ShaDar-Forge.bat'
if((Test-Path -LiteralPath $file) -and -not $Confirmed -and -not (Ask "Заменить $file?")){return $false}
$chosen=Get-ActiveEnvironment $r $false;if(-not $chosen){throw 'Не найдено окружение Forge.'}
$extra=$forgeFlags.Text.Trim()
if($extra -and ($extra -notmatch '^[A-Za-z0-9_.,:/=+ -]+$' -or $extra -notmatch '^--[A-Za-z]' -or $extra -match '(?i)(^|\s)--(?:port|autolaunch|share|server-name)(?=\s|=|$)')){throw 'Используйте простые флаги без кавычек; --port, --share, --server-name и --autolaunch не поддерживаются в этом поле.'}
$uvFlags=@('--uv','--uv-symlink','--uv-local-cache')
$entries=@(Split-ArgumentText $extra)
$uvEntries=@($entries | Where-Object {$uvFlags -contains $_.Flag})
$catalog=Get-ArgumentCatalog $r $chosen.Python $false
Assert-ForgePresetSelection $entries $catalog
$supportedUv=@($catalog.rows | Where-Object {$uvFlags -contains $_.flag} | ForEach-Object {$_.flag})
$canDefaultUv=($supportedUv -contains '--uv')
if($PackageManager -eq 'pip'){
$entries=@($entries | Where-Object {$uvFlags -notcontains $_.Flag})
$extra=Join-ArgumentText $entries
$uvEntries=@()
$ExactArguments=$true
}elseif($PackageManager -eq 'uv' -and $canDefaultUv){
if(-not @($uvEntries | Where-Object {$_.Flag -eq '--uv'}).Count){$extra=('--uv '+$extra).Trim();$entries=@(Split-ArgumentText $extra);$uvEntries=@($entries | Where-Object {$uvFlags -contains $_.Flag})}
}

$unsupported=@($uvEntries | Where-Object {$supportedUv -notcontains $_.Flag})
if($unsupported.Count -and -not $ExactArguments){
Log ('Исключены неподдерживаемые флаги из BAT для выбранной сборки: '+(($unsupported | ForEach-Object {$_.Flag}) -join ', '))
$entries=@($entries | Where-Object {$uvFlags -notcontains $_.Flag -or $supportedUv -contains $_.Flag})
$extra=Join-ArgumentText $entries
$uvEntries=@($entries | Where-Object {$uvFlags -contains $_.Flag})
}
foreach($entry in $uvEntries){if($supportedUv -notcontains $entry.Flag){throw ('Аргумент не найден в исходниках этой сборки Forge: '+$entry.Flag)}}
foreach($entry in $uvEntries){if($entry.Values.Count -or $entry.Inline -or @($uvEntries | Where-Object {$_.Flag -eq $entry.Flag}).Count -gt 1){throw ('Недопустимый или повторный аргумент: '+$entry.Flag)}}
# New launchers default to --uv. The argument editor and new archives save the exact choice.
if($canDefaultUv -and -not $ExactArguments -and -not @($uvEntries | Where-Object {$_.Flag -eq '--uv'}).Count){
    $defaultUv=$true
    if(Test-Path -LiteralPath $file -PathType Leaf){try{$oldArgs=Read-LauncherArguments $file $false ($supportedUv.Count -gt 0);$defaultUv=(@(Split-ArgumentText $oldArgs.Extra | Where-Object {$_.Flag -eq '--uv'}).Count -gt 0)}catch{Log 'Не удалось прочитать прежний режим uv; используется штатное значение.'}}
    if($defaultUv){$extra=('--uv '+$extra).Trim()}
}
$uvActive=(@(Split-ArgumentText $extra | Where-Object {$uvFlags -contains $_.Flag}).Count -gt 0)
if($uvActive){
    Refresh-ProcessPath
    if(-not (Try-Exe 'uv')){if(-not (Ask 'Для выбранных аргументов нужен uv. Установить его через WinGet?')){Log 'Создание BAT отменено: uv не установлен.';return $false};Install-SystemPackage 'astral-sh.uv';[void](Find-Exe 'uv')}
}
$flag=if($extra){' '+$extra}else{''}
$lines=@('@echo off','setlocal DisableDelayedExpansion','cd /d "%~dp0" || exit /b 1','set "PATH=%USERPROFILE%\.local\bin;%LOCALAPPDATA%\Microsoft\WinGet\Links;%ProgramFiles%\Git\cmd;%LOCALAPPDATA%\Programs\Git\cmd;%PATH%"','set "VIRTUAL_ENV="','set "PYTHONHOME="','set "PYTHONPATH="',('"%~dp0'+$chosen.Relative+'" launch.py --port '+[int]$forgePort.Value+$flag),'set "RC=%ERRORLEVEL%"','if not "%RC%"=="0" pause','exit /b %RC%')
if($uvActive){
$lines=@($lines[0..3])+@(('set "VIRTUAL_ENV=%~dp0'+$chosen.RelativeDir+'"'),'set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"')+@($lines[5..($lines.Count-1)])
}
if((Get-ForgeKind $r) -eq 'Forge original' -and -not $uvActive){
$idx=7;$lines=@($lines[0..($idx-1)])+@('if exist "ShaDar-build-constraints.txt" set "PIP_BUILD_CONSTRAINT=ShaDar-build-constraints.txt"','if exist "ShaDar-runtime-constraints.txt" set "PIP_CONSTRAINT=ShaDar-runtime-constraints.txt"')+@($lines[$idx..($lines.Count-1)])
}
if($forgeNoProxy.Checked){
 $lines=@($lines[0..1])+@('if defined NO_PROXY (set "NO_PROXY=127.0.0.1,localhost,::1,%NO_PROXY%") else set "NO_PROXY=127.0.0.1,localhost,::1"')+@($lines[2..($lines.Count-1)])
}
Write-ManagedLauncher $file $lines;
if((Resolve-Forge $forgePath.Text) -ieq $r){$script:forgeProxyRoot=$r}
Log "Создан $file";return $true
}
function Confirm-LauncherProxy([string]$file){
Assert-PlainPath $file
$lines=[IO.File]::ReadAllLines($file)
if(@($lines | Where-Object {$_ -match '(?i)^\s*(?:if defined NO_PROXY \(set|set)\s+"?NO_PROXY='}).Count){return}
if($lines.Count -lt 3 -or $lines[0] -ne '@echo off' -or $lines[1] -ne 'setlocal DisableDelayedExpansion'){Log 'Существующий BAT не похож на созданный менеджером. Настройку прокси можно добавить при создании нового BAT.';return}
if(-not (Ask "Добавить исключение localhost из прокси в существующий BAT запуска?`n$file`nОстальные параметры сохранятся, резервные копии не создаются.")){return}
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
# Preserve the original bytes, including any non-ASCII arguments or comments.
$bytes=[IO.File]::ReadAllBytes($file);$n=0;$pos=-1
for($i=0;$i -lt $bytes.Length;$i++){if($bytes[$i] -eq 10){$n++;if($n -eq 2){$pos=$i+1;break}}}
if($pos -lt 0 -or ($bytes[0] -ne 64)){Log 'Не удалось безопасно определить кодировку BAT. Создайте новый BAT запуска.';return}
$nl=if($pos -ge 2 -and $bytes[$pos-2] -eq 13){"`r`n"}else{"`n"}
$insert=[Text.Encoding]::ASCII.GetBytes('if defined NO_PROXY (set "NO_PROXY=localhost,127.0.0.1,::1,%NO_PROXY%") else set "NO_PROXY=localhost,127.0.0.1,::1"'+$nl)
$stream=New-Object IO.MemoryStream
try{$stream.Write($bytes,0,$pos);$stream.Write($insert,0,$insert.Length);$stream.Write($bytes,$pos,$bytes.Length-$pos);[IO.File]::WriteAllBytes($tmp,$stream.ToArray());[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value);Log "BAT обновлён: $file"}finally{$stream.Dispose();if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Confirm-ForgeLauncherEnvironment([string]$r,[string]$file){
Assert-PlainPath $file
# Repair only a recognizable manager-generated launcher, never an arbitrary user BAT.
$bytes=[IO.File]::ReadAllBytes($file)
if(@($bytes | Where-Object {$_ -gt 127}).Count){return}
$lines=[IO.File]::ReadAllLines($file,[Text.Encoding]::ASCII)
if($lines.Count -lt 8 -or $lines[0] -cne '@echo off' -or $lines[1] -cne 'setlocal DisableDelayedExpansion'){return}
if(-not @($lines | Where-Object {$_ -match '^"%~dp0venv\\Scripts\\python\.exe" launch\.py --port \d+.*(?:^|\s)--uv(?:-symlink|-local-cache)?(?:\s|$)'}).Count){return}
$idx=[Array]::IndexOf($lines,'set "VIRTUAL_ENV="')
if($idx -lt 0){return}
[void](Forge-Python $r)
if(-not (Ask "Исправить окружение uv в ранее созданном BAT?`n$file`nПараметры запуска сохранятся. Резервная копия не создаётся, venv не изменяется.")){throw 'Запуск отменён: старый BAT не исправлен.'}
$updated=@()
for($i=0;$i -lt $lines.Count;$i++){
if($i -eq $idx){$updated+=@('set "VIRTUAL_ENV=%~dp0venv"','set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"')}
else{$updated+=$lines[$i]}
}
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllLines($tmp,[string[]]$updated,[Text.Encoding]::ASCII);[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value);Log "BAT: uv теперь использует локальный venv."}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Open-ComfyLauncher([string]$r){
$file=Join-Path $r 'Start-ShaDar.bat'
if(-not (Test-Path -LiteralPath $file -PathType Leaf)){
    $py=Get-Python $r
    if(-not (Ask 'BAT запуска отсутствует. Создать Start-ShaDar.bat с выбранным Python и текущими настройками запуска?')){Log 'Запуск ComfyUI отменён.';return $false}
    if(-not (Make-Launcher $r $py $launchCpu.Checked)){return $false}
}
$active=Get-LauncherEnvironment $r $true
if($active){Log ('Python из BAT: '+$active.Python)}
Confirm-LauncherProxy $file
[void](Start-Process -FilePath $file -WorkingDirectory $r)
Log 'ComfyUI запущен через Start-ShaDar.bat. Готовность сервера проверяйте в его консоли.'
return $true
}
function Open-ForgeLauncher([string]$r){
if((Get-ForgeKind $r) -eq 'Forge original'){
$active=Get-ActiveEnvironment $r $false
if(-not $active -or -not (Test-ForgeClip $r $active.Python)){
Log 'CLIP отсутствует или не импортируется. Сначала используйте «Продолжить установку», чтобы установить CLIP. Штатный запуск не выполнен.'
return
}
}
$file=Get-SelectedForgeLauncher $r $false
if(-not (Test-Path -LiteralPath $file -PathType Leaf)){throw "Выбранный BAT не найден: $file. Создайте BAT ShaDar или измените галочку запуска."}
if((Split-Path -Leaf $file) -ieq 'Start-ShaDar-Forge.bat'){Confirm-ForgeLauncherEnvironment $r $file}
# Native launcher is executed as-is, using its own Python / venv / arguments.
[void](Start-Process -FilePath $file -WorkingDirectory $r)
Log ("Запуск через: "+$file)
Log 'Запуск Forge передан его собственному установщику. Дождитесь сообщения о готовности WebUI в консоли Forge; этот менеджер не подтверждает завершение установки.'
}
function New-Forge {
$cfg=Forge-Profile;$pv=$forgePy.Text.Trim();$tc=Forge-TorchConfig
$installClip=$true
if(-not $cfg.Uv){$installClip=Ask 'Установить CLIP для Forge Original? Нет — пропустить CLIP и вернуться к нему позже через «Продолжить установку».'}
if(-not (Choose-PackageManager)){return}
if($pv -notmatch '^3\.(10|11|12|13|14|15)(\.\d+)?$'){throw 'Укажите версию Python, например 3.13.12.'}
if(-not (Ask "Подготовить $($cfg.Name) с Python $pv?`nЗависимости ядра установит ShaDar через выбранный менеджер. Дополнительные штатные шаги Forge выполняются отдельно. Это отдельное окружение, не существующая сборка. $(if($tc){'Выбрана ручная установка PyTorch: '+$tc.Torch+' / '+$tc.Cuda}else{'PyTorch: версии автора, установит ShaDar.'})")){return}
$dest=Select-Folder 'Выберите НОВУЮ пустую папку Forge' $forgePath.Text;if(-not $dest){return}
if(@(Get-ChildItem -LiteralPath $dest -Force).Count){throw 'Папка должна быть пустой. Существующую сборку не перезаписываю.'}
if(-not (Ensure-Basics)){return};$git=Find-Exe 'git';$uv=Find-Exe 'uv'
$pins=@();if($tc){$pins=@(Resolve-TorchSelection $uv $pv $tc.Index $tc.Pre (Get-ForgeTorchPackages $tc) (Split-Path -Parent $dest))}
[void](Run-External $git @('ls-remote','--exit-code',$cfg.Repo,('refs/heads/'+$cfg.Branch)) (Split-Path -Parent $dest))
[void](Run-External $git @('clone','--progress','--branch',$cfg.Branch,$cfg.Repo,$dest) (Split-Path -Parent $dest))
if(-not (Test-Path -LiteralPath (Join-Path $dest 'launch.py') -PathType Leaf)){throw 'Не найден launch.py после клонирования.'}
Choose-NewCoreVersion $git $dest (Get-ForgeKind $dest)
Register-Install $dest (Get-ForgeKind $dest);$forgePath.Text=$dest;Sync-ForgeLauncherChoices $dest
if(-not $tc){$tc=Get-StockForgeTorch $dest;$pins=@(Resolve-TorchSelection $uv $pv $tc.Index $tc.Pre (Get-ForgeTorchPackages $tc) $dest)}
Log 'config.json создаёт сам Forge при первом запуске. Настройки браузера не изменяются заранее.'
[void](Run-External $uv @('--no-config','venv','--python',$pv,'--seed',(Join-Path $dest 'venv')) $dest)
$py=Forge-Python $dest;[void](Run-External $py @('--version') $dest)
if(-not $cfg.Uv){Prepare-OriginalForge $dest $py}
Install-ForgeTorch $dest $py $tc $pins
$ready=Complete-Forge $dest $cfg.Uv $installClip;$script:ok++
$launcherMade=Make-ForgeLauncher $dest $cfg.Uv -PackageManager $script:packageManager
if(-not $launcherMade){Log 'BAT не изменён; установка зависимостей завершена.'}
if($ready -and (Ask 'Запустить Forge в отдельной консоли? Дождитесь сообщения о готовности WebUI.')){Open-ForgeLauncher $dest}
}
function Update-Forge {
$r=Forge-Root;if(-not (Ask "Обновить только Git-код Forge?`n$r`nЗакройте Forge. Без сброса файлов и без установки пакетов.")){return}
if(Update-Git $r){$script:ok++}else{$script:skip++}
}
function Forge-Dependencies {
$r=Forge-Root;$py=Forge-Python $r
$req=Join-Path $r 'requirements_versions.txt';if(-not (Test-Path -LiteralPath $req -PathType Leaf)){$req=Join-Path $r 'requirements.txt'}
if(-not (Test-Path -LiteralPath $req -PathType Leaf)){throw 'Не найден файл requirements.'}
$mode=Show-MaintChoice 'Обновление зависимостей Forge' "Выбранная сборка: $r`nСтандартное — сохранить torch, torchvision, torchaudio. Полное — обновить также PyTorch." @('Стандартное (без PyTorch)','Полное (включая PyTorch)') $false 'Стандартное (без PyTorch)'
if(-not $mode){return}
if($mode -eq 'Стандартное (без PyTorch)'){
if(-not (Choose-PackageManager)){return}
if(-not (Ask "Обновить зависимости из $req в $py?`nЗакройте Forge. PyTorch сохраняется. install.py расширений не запускается.")){return}
Install-Requirements $r $py $req -Upgrade;$script:ok++;return
}
$active=Get-ActiveEnvironment $r $false
if(-not $active -or $active.Portable){throw 'Полное обновление доступно только для локального venv.'}
Assert-PlainPath $active.Path;Assert-PlainPath $py
if(-not [IO.File]::Exists((Join-Path $active.Path 'pyvenv.cfg'))){throw 'Не найден pyvenv.cfg.'}
Assert-MaintTorchIdle $active.Path
# Use the actual Python of this installation, not the new-install selector.
$probe=Run-External $py @('-I','-c','import sys,struct,json; print(json.dumps({"version":".".join(map(str,sys.version_info[:3])),"prefix":sys.prefix,"base":sys.base_prefix,"bits":struct.calcsize("P")*8,"platform":sys.platform,"implementation":sys.implementation.name}))') $r -Quiet
$info=($probe.Out -join "`n") | ConvertFrom-Json
if([IO.Path]::GetFullPath([string]$info.prefix).TrimEnd('\') -ine [IO.Path]::GetFullPath($active.Path).TrimEnd('\') -or $info.prefix -ieq $info.base -or $info.bits -ne 64 -or $info.platform -ne 'win32' -or $info.implementation -ne 'cpython'){throw 'Не подтверждён локальный Windows x64 CPython venv.'}
$pv=[string]$info.version
$torchMode=Show-MaintChoice 'Полное обновление — PyTorch' "Python выбранного venv: $pv.`nШтатный — версии из исходников этой сборки. Ручной — Stable/Nightly, CUDA и версия, выбранные на странице Forge." @('Штатный (из исходников Forge)','Ручной (выбор на странице Forge)') $false 'Штатный (из исходников Forge)'
if(-not $torchMode){return}
if($torchMode -eq 'Штатный (из исходников Forge)'){$cfg=Get-StockForgeTorch $r}else{$cfg=Forge-TorchConfig;if(-not $cfg){throw 'Для ручного режима выберите Stable или Nightly на странице Forge и повторите обновление.'}}
$uv=Find-Exe 'uv'
$pins=@(Resolve-TorchSelection $uv $pv $cfg.Index $cfg.Pre (Get-ForgeTorchPackages $cfg) $r)
$before=Get-Packages $py $r
$old=@(foreach($n in @('torch','torchvision','torchaudio')){if($before.ContainsKey($n)){"$n = $($before[$n])"}else{"$n = не установлен"}})
# One resolver transaction includes the pinned wheel family and the core requirements.
# The explicit PyTorch index has priority; PyPI is the default for other requirements.
$installArgs=@('--no-config','pip','install','--python',$py,'--index',$cfg.Index,'--default-index','https://pypi.org/simple','--index-strategy','unsafe-best-match','--prerelease',$cfg.Pre,'--requirements',$req,'--upgrade','--no-progress','--color','never')+@($pins)
if(-not $builds.Checked){$installArgs+='--no-build'}else{foreach($n in @('torch','torchvision','torchaudio')){$installArgs+=@('--only-binary',$n)}}
$plan=Run-External $uv ($installArgs+@('--dry-run')) $r -AllowFailure
if($plan.Code -ne 0 -and -not $builds.Checked -and ((@($plan.Out)+@($plan.Err)) -join "`n") -match '(?i)building from source is disabled|no usable wheels|no-build|source distributions are disabled'){
if(-not (Ask 'Для некоторых зависимостей нет подходящих wheel. Разрешить сборку из исходников только для этой операции? PyTorch останется бинарным.')){return}
$installArgs=@($installArgs | Where-Object {$_ -ne '--no-build'})
foreach($n in @('torch','torchvision','torchaudio')){$installArgs+=@('--only-binary',$n)}
$plan=Run-External $uv ($installArgs+@('--dry-run')) $r -AllowFailure
}
if($plan.Code -ne 0){throw 'PyTorch и требования ядра не удалось совместить. Установка не начата.'}
$changes=@(@($plan.Out)+@($plan.Err) | Where-Object {$_ -match '^\s*[-+~]\s+[A-Za-z0-9_.-]+'})
$preview=(@($changes | Select-Object -First 10) -join "`n");if(-not $preview){$preview='Полный план см. в журнале.'}
if($changes.Count -gt 10){$preview+="`nОстальные изменения см. в журнале."}
if(-not (Ask "Полностью обновить зависимости выбранного Forge?`n$r`nPython $pv`nИндекс: $($cfg.Index)`nСейчас:`n$($old -join "`n")`nБудет:`n$($pins -join "`n")`n$preview`n`nУскорители и расширения могут стать несовместимыми. Автоматического отката нет. Закройте Forge.")){return}
Check-Cancel;Assert-MaintTorchIdle $active.Path
try{
[void](Run-External $uv $installArgs $r)
Assert-TorchSelection $r $py $pins
}catch{$script:unsafeChange=$true;throw}
Log 'Полное обновление ядра и выбранного PyTorch завершено. Расширения не обновлялись.'
$script:ok++
}


function Forge-ExtensionDir([string]$r){
$d=Join-Path $r 'extensions';[void][IO.Directory]::CreateDirectory($d)
if((Get-Item -LiteralPath $d -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Папка extensions является ссылкой; автоматическое обслуживание отменено.'};return $d
}
function Install-ForgeExtension {
$r=Forge-Root;$dir=Forge-ExtensionDir $r;$url=Input-Url;if(-not $url){return}
if($url -notmatch '^https://github\.com/([A-Za-z0-9][A-Za-z0-9-]*)/([A-Za-z0-9_.-]+?)(?:\.git)?/?$'){throw 'Разрешена только HTTPS-ссылка на репозиторий GitHub.'}
$owner=$Matches[1];$name=$Matches[2];if($name -in @('.','..') -or $name -match '[. ]$' -or $name -match '^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)'){throw 'Недопустимое имя папки.'}
$dest=Join-Path $dir $name;if(Test-Path -LiteralPath $dest){throw 'Расширение уже существует.'};$url="https://github.com/$owner/$name.git"
if(-not (Ask "Клонировать $url в $dest?`nЗакройте Forge. Устанавливайте только доверенные расширения.")){return}
if($forgeExtDeps.Checked){$py=Forge-Python $r;[void](Find-Exe 'uv')}
Clone-Repository (Find-Exe 'git') $url $dest $dir
if($forgeExtDeps.Checked){Install-Requirements $r $py (Join-Path $dest 'requirements.txt')}
if(Test-Path -LiteralPath (Join-Path $dest 'install.py')){Log 'install.py не запускается менеджером: выполнится штатным механизмом Forge при следующем запуске, если разрешено. Он может изменить пакеты.'}
$script:ok++
}
function Update-ForgeExtensions {
$r=Forge-Root;$dir=Forge-ExtensionDir $r
$nodes=@(Get-ChildItem -LiteralPath $dir -Directory | Where-Object {-not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -and (Test-Path -LiteralPath (Join-Path $_.FullName '.git'))} | Select-Object -ExpandProperty FullName)
if(-not $nodes.Count){Log 'Git-репозитории расширений не найдены.';return}
$chosen=@(Choose-Nodes $nodes 'Какие расширения Forge обновить?');if(-not $chosen.Count){return}
if(-not (Ask "Обновить $($chosen.Count) расширений? Закройте Forge. Локальные изменения не сбрасываются.")){return}
if($forgeExtDeps.Checked){$py=Forge-Python $r;[void](Find-Exe 'uv')}
foreach($n in $chosen){Check-Cancel;try{Log ('--- '+$n);if(-not (Update-Git $n)){$script:skip++;continue};if($forgeExtDeps.Checked){Install-Requirements $r $py (Join-Path $n 'requirements.txt')};$script:ok++}catch{Check-Cancel;if($script:unsafeChange){throw};$script:bad++;Log ('ОШИБКА: '+$_.Exception.Message)}}
}

# v0.2.4: local per-installation maintenance state. No changes to global Git/Python settings.
function Get-MaintenanceDir([string]$r){
$hash=[Security.Cryptography.SHA256]::Create()
try{$id=([BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes([IO.Path]::GetFullPath($r).TrimEnd('\').ToLowerInvariant())))).Replace('-','').ToLowerInvariant()}finally{$hash.Dispose()}
$d=Join-Path $env:LOCALAPPDATA ('ShaDar\AI Installer\maintenance\'+$id)
[void][IO.Directory]::CreateDirectory($d);return $d
}
function Write-MaintenanceText([string]$file,[string]$value){
Assert-PlainPath $file
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllText($tmp,$value,$utf8);if([IO.File]::Exists($file)){[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$file)}}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Get-LauncherBackupPath([string]$file){
$d=Get-MaintenanceDir (Split-Path -Parent $file)
return (Join-Path $d ((Split-Path -Leaf $file)+'.previous'))
}
function Save-PreviousLauncher([string]$file){ Assert-PlainPath $file }

function Write-ManagedLauncher([string]$file,[string[]]$lines){
Assert-PlainPath $file
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllLines($tmp,$lines,[Text.Encoding]::ASCII);if([IO.File]::Exists($file)){[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$file)}}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Get-LauncherFile([string]$r,[bool]$isComfy){
$n=if($isComfy){'Start-ShaDar.bat'}else{'Start-ShaDar-Forge.bat'};return (Join-Path $r $n)
}
function Get-EnvironmentCandidates([string]$r,[bool]$isComfy){
$result=@();$bases=@($r)
if($isComfy -and (Split-Path -Leaf $r) -ieq 'ComfyUI'){$bases+=(Split-Path -Parent $r)}
foreach($base in $bases){
foreach($d in @(Get-ChildItem -LiteralPath $base -Directory -Force -ErrorAction SilentlyContinue)){
if($d.Attributes -band [IO.FileAttributes]::ReparsePoint){continue}
if($d.Name -notmatch '^[A-Za-z0-9_.-]+$'){continue}
if($base -ine $r -and $d.Name -notin @('venv','.venv','python_embeded','python_embedded')){continue}
$portable=$isComfy -and $d.Name -in @('python_embeded','python_embedded')
$py=if($portable){Join-Path $d.FullName 'python.exe'}else{Join-Path $d.FullName 'Scripts\python.exe'}
if(-not $portable -and -not [IO.File]::Exists((Join-Path $d.FullName 'pyvenv.cfg'))){continue}
if(-not [IO.File]::Exists($py)){continue}
$rel=if($base -ieq $r){$d.Name}else{'..\'+$d.Name}
$relPy=if($portable){$rel+'\python.exe'}else{$rel+'\Scripts\python.exe'}
$result+=[pscustomobject]@{Name=$d.Name;Path=$d.FullName;Python=$py;Relative=$relPy;RelativeDir=$rel;Portable=$portable}
}
}
return @($result | Sort-Object @{Expression={if($_.Name -eq 'venv'){0}elseif($_.Name -eq '.venv'){1}else{2}}},Name)
}
function Get-LauncherEnvironment([string]$r,[bool]$isComfy){
$f=Get-LauncherFile $r $isComfy
if(-not [IO.File]::Exists($f)){return $null}
$pattern='^"%~dp0([^"\r\n]+)"\s+(?:-s\s+)?(?:main|launch)\.py(?:\s|$)'
$lines=@([IO.File]::ReadAllLines($f) | Where-Object {$_ -match $pattern})
if($lines.Count -ne 1){return $null}
$m=[regex]::Match($lines[0],$pattern,[Text.RegularExpressions.RegexOptions]::IgnoreCase)
$p=[IO.Path]::GetFullPath((Join-Path $r $m.Groups[1].Value))
return (Get-EnvironmentCandidates $r $isComfy | Where-Object {$_.Python -ieq $p} | Select-Object -First 1)
}
function Get-ActiveEnvironment([string]$r,[bool]$isComfy){
$all=@(Get-EnvironmentCandidates $r $isComfy)
$fromBat=$null;try{$fromBat=Get-LauncherEnvironment $r $isComfy}catch{};if($fromBat){return $fromBat}
$f=Join-Path (Get-MaintenanceDir $r) 'active-python.txt'
if([IO.File]::Exists($f)){$p=[IO.File]::ReadAllText($f).Trim();$e=$all|Where-Object {$_.Python -ieq $p}|Select-Object -First 1;if($e){return $e}}
return ($all|Select-Object -First 1)
}
function Set-ActiveEnvironment([string]$r,[bool]$isComfy,$e){
$valid=Get-EnvironmentCandidates $r $isComfy | Where-Object {$_.Python -ieq $e.Python} | Select-Object -First 1
if(-not $valid){throw 'Окружение не относится к этой сборке или отсутствует.'};$e=$valid
Assert-PlainPath $e.Path
[void](Run-External $e.Python @('--version') $r)
$file=Get-LauncherFile $r $isComfy
if([IO.File]::Exists($file)){
Assert-PlainPath $file
$bytes=[IO.File]::ReadAllBytes($file);if(@($bytes | Where-Object {$_ -gt 127}).Count){throw 'Нестандартная кодировка BAT. Создайте новый BAT через менеджер.'}
$lines=[IO.File]::ReadAllLines($file,[Text.Encoding]::ASCII)
$pat=if($isComfy){'^"%~dp0[^"\r\n]+"( -s main\.py --listen 127\.0\.0\.1 --port [0-9]+ [A-Za-z0-9_.,:/=+ -]+)$'}else{'^"%~dp0[^"\r\n]+"( launch\.py --port [0-9]+(?: [A-Za-z0-9_.,:/=+ -]+)?)$'}
$hits=@(for($i=0;$i -lt $lines.Count;$i++){if($lines[$i] -match $pat){$i}})
if($lines.Count -lt 6 -or $lines[0] -cne '@echo off' -or $lines[1] -cne 'setlocal DisableDelayedExpansion' -or $hits.Count -ne 1){throw 'Не удалось безопасно распознать BAT. Другие файлы не изменены.'}
$idx=$hits[0];$m=[regex]::Match($lines[$idx],$pat);$lines[$idx]='"%~dp0'+$e.Relative+'"'+$m.Groups[1].Value
if(-not $isComfy){
$hitsEnv=@(for($i=0;$i -lt $lines.Count;$i++){if($lines[$i] -match '^set "VIRTUAL_ENV=.*"$'){$i}})
if($hitsEnv.Count -ne 1){throw 'BAT Forge не содержит ожидаемую настройку VIRTUAL_ENV. Сначала создайте BAT заново.'}
$launchArgs=Read-LauncherArguments $file $false $true
$useUv=(@(Split-ArgumentText $launchArgs.Extra | Where-Object {$_.Flag -in @('--uv','--uv-symlink','--uv-local-cache')}).Count -gt 0)
$lines[$hitsEnv[0]]=if($useUv){'set "VIRTUAL_ENV=%~dp0'+$e.RelativeDir+'"'}else{'set "VIRTUAL_ENV="'}
if($useUv -and $lines -notcontains 'set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"'){
$i=$hitsEnv[0];$lines=@($lines[0..$i])+@('set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"')+@($lines[($i+1)..($lines.Count-1)])
}elseif(-not $useUv){$lines=@($lines | Where-Object {$_ -cne 'set "PATH=%VIRTUAL_ENV%\Scripts;%PATH%"'})}
}
Assert-PlainPath $file
$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllLines($tmp,[string[]]$lines,[Text.Encoding]::ASCII);[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value)}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
Write-MaintenanceText (Join-Path (Get-MaintenanceDir $r) 'active-python.txt') $e.Python
if($isComfy -and (Resolve-Root $rootBox.Text) -ieq $r){Refresh-Env;$pythonBox.SelectedItem=$e.Python}
Log ('Выбрано окружение: '+$e.Python+$(if(-not [IO.File]::Exists($file)){' (создайте BAT запуска на вкладке программы).'}))
}
function Show-MaintChoice([string]$title,[string]$hint,[string[]]$values,[bool]$editable=$false,[string]$initial=''){
$d=New-Object Windows.Forms.Form;$d.Text=$title;$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(900,170);$d.FormBorderStyle='FixedDialog';$d.MaximizeBox=$false;$d.MinimizeBox=$false;$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$l=New-Object Windows.Forms.Label;$l.Text=$hint;$l.SetBounds(14,12,872,65);$d.Controls.Add($l)
$c=New-Object Windows.Forms.ComboBox;$c.SetBounds(14,80,872,30);$c.BackColor=$panelColor;$c.ForeColor=$fg;$c.DropDownStyle=if($editable){'DropDown'}else{'DropDownList'}
if($values.Count){[void]$c.Items.AddRange($values);$c.SelectedIndex=0};if($initial){$c.Text=$initial};$d.Controls.Add($c)
$y=New-Object Windows.Forms.Button;$y.Text='Продолжить';$y.SetBounds(610,123,136,34);$y.DialogResult='OK';$d.AcceptButton=$y;$d.Controls.Add($y)
$n=New-Object Windows.Forms.Button;$n.Text='Отмена';$n.SetBounds(756,123,130,34);$n.DialogResult='Cancel';$d.CancelButton=$n;$d.Controls.Add($n)
try{if($d.ShowDialog($form) -eq 'OK'){return $c.Text.Trim()}}finally{$d.Dispose()}
return $null
}
function Get-CoreBranch([string]$git,[string]$r,[string]$kind){
switch($kind){'Forge Neo'{return 'neo'};'Forge Classic'{return 'classic'};'Forge Neo (torch)'{return 'torch'};'Forge original'{return 'main'}}
$res=Run-External $git @('symbolic-ref','--quiet','--short','refs/remotes/origin/HEAD') $r -Quiet -AllowFailure
$s=($res.Out -join '').Trim();if($res.Code -eq 0 -and $s -match '^origin/(.+)$'){return $Matches[1]}
foreach($name in @('master','main')){if((Run-External $git @('show-ref','--verify','--quiet',('refs/remotes/origin/'+$name)) $r -Quiet -AllowFailure).Code -eq 0){return $name}}
throw 'Основная ветка origin не определена.'
}
function Get-CoreState([string]$git,[string]$r){
Assert-GitRoot $git $r
$commit=((Run-External $git @('rev-parse','--verify','HEAD') $r -Quiet).Out -join '').Trim()
if($commit -notmatch '^[0-9a-f]{40,64}$'){throw 'Не удалось определить коммит.'}
$b=Run-External $git @('symbolic-ref','--quiet','--short','HEAD') $r -Quiet -AllowFailure
return [pscustomobject]@{Commit=$commit;Branch=($b.Out -join '').Trim()}
}
function Read-VersionRecords($value){
if($null -eq $value){return};if($value -is [array]){foreach($item in $value){Read-VersionRecords $item};return}
if($value.Commit -is [string] -and $value.Commit -match '^[0-9a-f]{40,64}$'){$value}
}
function Get-VersionHistory([string]$r){
$f=Join-Path (Get-MaintenanceDir $r) 'versions.json'
if([IO.File]::Exists($f)){$obj=ConvertFrom-Json ([IO.File]::ReadAllText($f));Read-VersionRecords $obj};return
}
function Save-VersionPoint([string]$git,[string]$r,[string]$reason){
$state=Get-CoreState $git $r
$point=[pscustomobject]@{Date=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss');Reason=$reason;Commit=$state.Commit;Branch=$state.Branch}
$list=@($point)+@(Get-VersionHistory $r);$list=@($list|Select-Object -First 20)
Write-MaintenanceText (Join-Path (Get-MaintenanceDir $r) 'versions.json') (ConvertTo-Json -InputObject $list -Depth 6)
Log "Точка отката: $($state.Commit.Substring(0,12)) / $($state.Branch). Только сведения Git."
}

function Select-CoreRevision([string]$git,[string]$r,[string]$kind,[bool]$fresh=$false){
$branch=Get-CoreBranch $git $r $kind;$base='refs/remotes/origin/'+$branch
if(-not $fresh){[void](Run-External $git @('fetch','--progress','--tags','origin') $r)}
$refs=@('Последняя версия ('+$branch+')')
$tags=(Run-External $git @('tag','--merged',$base,'--sort=-version:refname') $r -Quiet).Out
$refs+=@($tags|Where-Object {$_}|Select-Object -First 500|ForEach-Object {'tag: '+$_})
if($kind -eq 'ComfyUI'){
$branches=(Run-External $git @('for-each-ref','--format=%(refname:strip=3)','refs/remotes/origin') $r -Quiet).Out
$refs+=@($branches|Where-Object {$_ -and $_ -ne 'HEAD'}|ForEach-Object {'branch: '+$_})
}
$commits=(Run-External $git @('log','-n','100','--format=%H %s',$base) $r -Quiet).Out
$refs+=@($commits|Where-Object {$_}|ForEach-Object {'commit: '+$_})
$pick=Show-MaintChoice 'Выбор версии ядра' "Выберите тег, ветку или коммит. Можно вставить SHA вручную. Для Forge допускаются версии текущего варианта ($branch).`nСмена версии не меняет зависимости автоматически." $refs $true
if(-not $pick){return $null}
$ref=$null;$latest=$false
if($pick -eq $refs[0]){$ref=$base;$latest=$true}
elseif($pick -match '^tag: (.+)$'){$ref='refs/tags/'+$Matches[1]}
elseif($pick -match '^branch: (.+)$' -and $kind -eq 'ComfyUI'){$ref='refs/remotes/origin/'+$Matches[1]}
elseif($pick -match '^(?:commit: )?([0-9a-fA-F]{7,64})(?:\s.*)?$'){$ref=$Matches[1]}
else{throw 'Выберите строку списка или введите SHA коммита.'}
if($ref -match '[\r\n\x00]' -or $ref.Length -gt 256){throw 'Некорректная ссылка Git.'}
$commit=((Run-External $git @('rev-parse','--verify','--end-of-options',($ref+'^{commit}')) $r -Quiet).Out -join '').Trim()
if($commit -notmatch '^[0-9a-f]{40,64}$'){throw 'Некорректный коммит.'}
if($kind -ne 'ComfyUI' -and (Run-External $git @('merge-base','--is-ancestor',$commit,$base) $r -Quiet -AllowFailure).Code -ne 0){throw 'Коммит не принадлежит истории выбранного варианта Forge.'}
return [pscustomobject]@{Commit=$commit;Latest=$latest;Branch=$branch;Label=$pick}
}
function Switch-CoreRevision([string]$git,[string]$r,[string]$kind,$choice,[bool]$fresh=$false){
$state=Get-CoreState $git $r
if((Run-External $git @('status','--porcelain','--untracked-files=no') $r -Quiet).Out.Count){throw 'Есть локальные изменения отслеживаемых файлов. Сначала сохраните их в Git. Ничего не сброшено.'}
if($state.Commit -eq $choice.Commit -and (-not $choice.Latest -or $state.Branch -eq $choice.Branch)){Log 'Эта версия уже выбрана.';return}
if(-not $fresh){Save-VersionPoint $git $r 'Перед сменой версии'}
if($choice.Latest){
$branch=$choice.Branch
$local=Run-External $git @('show-ref','--verify','--quiet',('refs/heads/'+$branch)) $r -Quiet -AllowFailure
if($local.Code -eq 0){
$tip=((Run-External $git @('rev-parse','--verify',('refs/heads/'+$branch)) $r -Quiet).Out -join '').Trim()
if((Run-External $git @('merge-base','--is-ancestor',$tip,$choice.Commit) $r -Quiet -AllowFailure).Code -ne 0){throw 'Локальная основная ветка содержит собственные коммиты. Автоматический откат основной ветки запрещён.'}
[void](Run-External $git @('-c','submodule.recurse=false','checkout','--no-overwrite-ignore',$branch) $r)
[void](Run-External $git @('-c','submodule.recurse=false','merge','--ff-only','--no-autostash','--no-overwrite-ignore',$choice.Commit) $r)
}else{[void](Run-External $git @('-c','submodule.recurse=false','checkout','--no-overwrite-ignore','-b',$branch,'--track',('origin/'+$branch)) $r)}
}else{
$prefix=switch($kind){'Forge Neo'{'neo'};'Forge Classic'{'classic'};'Forge Neo (torch)'{'torch'};'Forge original'{'original'};default{'comfy'}}
$name='shadar-'+$prefix+'-'+$choice.Commit.Substring(0,10)+'-'+[Guid]::NewGuid().ToString('N').Substring(0,6)
[void](Run-External $git @('-c','submodule.recurse=false','checkout','--no-overwrite-ignore','-b',$name,$choice.Commit) $r)
}
$now=Get-CoreState $git $r;if($now.Commit -ne $choice.Commit){throw 'Итоговый коммит отличается от выбранного. Проверьте Git.'}
Log ('Выбрана версия '+$now.Commit+' / '+$now.Branch+'. Зависимости не изменены.')
}
function Choose-NewCoreVersion([string]$git,[string]$r,[string]$kind){
if(-not (Ask 'Использовать последнюю версию выбранного репозитория? Да — продолжить. Нет — выбрать тег/коммит.')){
$choice=Select-CoreRevision $git $r $kind $true;if(-not $choice){throw 'Выбор версии отменён. Репозиторий уже скачан; окружение не создано.'};Switch-CoreRevision $git $r $kind $choice $true
}
}
function Restore-CoreVersion([string]$r,[string]$kind){
if($kind -notin @('ComfyUI','Forge Neo','Forge Classic','Forge original','Forge Neo (torch)')){throw 'Тип Forge не определён.'}
$history=@(Get-VersionHistory $r);if(-not $history.Count){throw 'Нет записей отката. Они появятся после обновления или смены версии.'}
$labels=@($history|ForEach-Object {"$($_.Date) | $($_.Commit.Substring(0,12)) | $($_.Branch) | $($_.Reason)"})
$pick=Show-MaintChoice 'История версий и откат' 'Откат меняет только ядро. Пакеты, расширения и модели не восстанавливаются автоматически. Откат сам записывается в историю.' $labels
if(-not $pick){return};$i=[Array]::IndexOf($labels,$pick);if($i -lt 0){throw 'Запись истории не найдена.'};$entry=$history[$i]
$git=Find-Exe 'git';$commit=$entry.Commit
[void](Run-External $git @('cat-file','-e',($commit+'^{commit}')) $r -Quiet)
if(-not (Ask "Закройте программу. Откатить ядро в $r на $commit ?`nСуществующее окружение не изменится.")){return}
Switch-CoreRevision $git $r $kind ([pscustomobject]@{Commit=$commit;Latest=$false;Branch='';Label=$pick})
$script:ok++
}
function New-MaintEnvironment($entry,[bool]$recreate=$false,$selected=$null){
$r=Get-ModelRoot $entry;$isComfy=$entry.Kind -eq 'ComfyUI';$active=Get-ActiveEnvironment $r $isComfy
$old=$active;$same=$false;$stock=$null;$stockPins=@()
if($recreate){
if(-not $selected){throw 'Выберите окружение для пересоздания.'}
$old=Get-EnvironmentCandidates $r $isComfy | Where-Object {$_.Python -ieq $selected.Python} | Select-Object -First 1
if(-not $old){throw 'Выбранное окружение больше не найдено.'}
$choices=@('Пересоздать под прежним именем','Создать другое окружение рядом')
$choice=Show-MaintChoice 'Пересоздание venv' 'Под прежним именем — старое окружение удаляется без резервной копии и создаётся заново. Рядом — отдельное окружение.' $choices
if(-not $choice){return};$same=$choice -eq $choices[0]
if($same){
if($old.Portable -or $old.Name -notmatch '^(?:venv|\.venv|venv-[A-Za-z0-9][A-Za-z0-9_-]{0,62})$' -or (Split-Path -Parent $old.Path) -ine $r){throw 'Пересоздание под прежним именем разрешено только для локальных venv, .venv и venv-*. Portable не изменяется.'}
Assert-PlainPath $old.Path
}
}
$default=switch($entry.Kind){'Forge Neo'{'3.13.12'};'Forge Classic'{'3.11'};'Forge Neo (torch)'{'3.13.12'};'Forge original'{'3.10.6'};default{$pyVersion.Text}}
if($old){try{$v=Run-External $old.Python @('--version') $r -Quiet -AllowFailure;if($v.Code -eq 0 -and ($v.Out -join '') -match 'Python (3\.\d+\.\d+)'){$default=$Matches[1]}}catch{Check-Cancel;Log 'Версию прежнего Python определить не удалось; выберите версию вручную.'}}
$pv=Show-MaintChoice 'Python для нового окружения' 'Выберите версию Python. uv при необходимости скачает интерпретатор. Существующее окружение не удаляется без подтверждения.' @('3.13.12','3.13','3.12','3.11','3.10','3.14','3.15') $true $default
if(-not $pv){return};if($pv -notmatch '^3\.(10|11|12|13|14|15)(\.\d+)?$'){throw 'Неверная версия Python.'}
if($same){$name=$old.Name}else{
$initial=if(Test-Path -LiteralPath (Join-Path $r 'venv')){'venv-'+(Get-Date -Format 'yyyyMMdd-HHmmss')}else{'venv'}
$name=Show-MaintChoice 'Имя окружения' 'Допустимы venv, .venv и venv-*. Существующую папку не заменяем: для этого используйте пересоздание.' @('venv','.venv',$initial) $true $initial
if(-not $name){return};if($name -notmatch '^(?:venv|\.venv|venv-[A-Za-z0-9][A-Za-z0-9_-]{0,62})$'){throw 'Допустимы venv, .venv и venv-имя (латинские буквы, цифры, дефис, подчёркивание).'}
}
$path=Join-Path $r $name;Assert-PlainPath $path
if(-not $same -and @(Get-ChildItem -LiteralPath $r -Force | Where-Object {$_.Name -ieq $name}).Count){throw 'Папка с таким именем уже существует. Выберите другое имя или пересоздайте окружение.'}
$mode=Show-MaintChoice 'Подготовка пакетов' $(if($isComfy){'Подготовить PyTorch и requirements ядра (выбор ниже), либо создать пустой venv.'}else{'Подготовить PyTorch и базовые компоненты Forge либо создать пустой venv. Остальные зависимости Forge устанавливает при запуске.'}) @('Подготовить окружение','Только создать venv')
if(-not $mode){return}
$torchArgs=$null;$fc=$null;$cpu=$false
if($mode -eq 'Подготовить окружение' -and -not $isComfy){$fc=Show-MaintChoice 'PyTorch для Forge' 'Штатный — версии из исходников Forge. PyTorch устанавливает ShaDar.' @('Штатный','Stable','Nightly');if(-not $fc){return}}
if($mode -eq 'Подготовить окружение' -and ($isComfy -or $fc -in @('Stable','Nightly'))){
$channel=if($isComfy){Show-MaintChoice 'PyTorch' 'Stable либо Nightly. Выберите канал, затем CUDA и точную версию.' @('Stable','Nightly')}else{$fc};if(-not $channel){return}
$nightly=$channel -eq 'Nightly'
try{$cudaList=@(Get-ChannelCudaList $nightly $true)}catch{Check-Cancel;Log ('Не удалось обновить список CUDA: '+$_.Exception.Message);$cudaList=@(Get-ChannelCudaList $nightly)}
$defaultCuda=if($cudaList -contains $cudaChoice.Text){$cudaChoice.Text}elseif($nightly -and $cudaList -contains 'cu132'){'cu132'}elseif($cudaList -contains 'cu130'){'cu130'}else{$cudaList[0]}
$cuda=Show-MaintChoice 'Индекс PyTorch' 'Выберите CUDA или CPU для нового окружения. Версии пакетов предыдущего venv не изменятся.' $cudaList $true $defaultCuda
if(-not $cuda){return};$cuda=$cuda.ToLowerInvariant();if($cuda -notmatch '^(cpu|cu\d{2,4})$'){throw 'Некорректный индекс CUDA.'};$cpu=$cuda -eq 'cpu'
try{$versionList=@(Get-OfficialTorchVersions $pv $cuda $nightly $true)}catch{Check-Cancel;Log ('Не удалось загрузить версии PyTorch: '+$_.Exception.Message);$versionList=@()}
$ver=Show-MaintChoice 'Версия PyTorch' 'Latest = последняя совместимая. Выберите версию из официального индекса или введите вручную.' (@('Latest')+@($versionList)) $true 'Latest';if(-not $ver){return}
$pack='torch';if($ver -ne 'Latest'){if($ver -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cpu|cu\d{2,4}))?$'){throw 'Неверная версия torch.'};$pack='torch=='+$ver}
$index='https://download.pytorch.org/whl/'+$(if($channel -eq 'Nightly'){'nightly/'}else{''})+$cuda
$torchArgs=@('--no-config','pip','install','--python',(Join-Path $path 'Scripts\python.exe'),'--index-url',$index,'--prerelease',$(if($channel -eq 'Nightly'){'allow'}else{'disallow'}),'--no-build','--no-progress',$pack,'torchvision','torchaudio')
}
$hint=if($same){'Старый venv будет безвозвратно удалён, новый создан под прежним именем. Резервная копия и автоматический откат не предусмотрены.'}else{'Старое окружение не изменяется.'}
if(-not (Ask "$(if($same){'Пересоздать'}else{'Создать'}) $path с Python $pv?`nЗакройте Forge/ComfyUI и все CMD/Python этого окружения.`n$hint")){return}
if(-not (Ensure-Basics)){return};$uv=Find-Exe 'uv';$pins=@()
if($torchArgs){$pins=@(Resolve-TorchSelection $uv $pv $index $(if($channel -eq 'Nightly'){'allow'}else{'disallow'}) @($pack,'torchvision','torchaudio') $r);$torchArgs=@($torchArgs[0..($torchArgs.Count-4)])+@($pins)}
if($fc -eq 'Штатный'){$stock=Get-StockForgeTorch $r;$stockPins=@(Resolve-TorchSelection $uv $pv $stock.Index $stock.Pre (Get-ForgeTorchPackages $stock) $r)}
if($same){
Check-Cancel;Assert-PlainPath $path
if(-not [IO.File]::Exists((Join-Path $path 'pyvenv.cfg'))){throw 'Не найден pyvenv.cfg. Пересоздание отменено.'}
$prefix=$path.TrimEnd('\')+'\'
$running=@(Get-CimInstance Win32_Process -ErrorAction Stop | Where-Object {($_.ExecutablePath -and $_.ExecutablePath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) -or ($_.Name -match '^(pythonw?|uv)\.exe$' -and $_.CommandLine -and $_.CommandLine.IndexOf($prefix,[StringComparison]::OrdinalIgnoreCase) -ge 0)})
if($running.Count){throw 'Окружение используется запущенными процессами. Закройте сборку и её Python/CMD.'}
# Reject nested reparse points as in explicit environment removal.
$q=New-Object 'System.Collections.Generic.Queue[string]';$q.Enqueue($path)
while($q.Count){Check-Cancel;[Windows.Forms.Application]::DoEvents();$d=$q.Dequeue();foreach($f in @(Get-ChildItem -LiteralPath $d -Force)){if($f.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Внутри обнаружена ссылка; удаление отменено: $($f.FullName)"};if($f.PSIsContainer){$q.Enqueue($f.FullName)}}}
Check-Cancel;Assert-PlainPath $path
Remove-Item -LiteralPath $path -Recurse -Force -ErrorAction Stop
Log "Старое окружение удалено: $path. Резервная копия не создавалась."
}
try{
Check-Cancel
if(Test-Path -LiteralPath $path){throw 'Целевая папка уже существует.'}
[void](Run-External $uv @('--no-config','venv','--python',$pv,'--seed',$path) $r)
$py=Join-Path $path 'Scripts\python.exe';[void](Run-External $py @('--version') $r)
if($mode -eq 'Подготовить окружение'){
if($stock){Install-ForgeTorch $r $py $stock $stockPins}
if($torchArgs){[void](Run-External $uv ($torchArgs+@('--dry-run')) $r);[void](Run-External $uv $torchArgs $r);Assert-TorchSelection $r $py $pins;$pk=Get-Packages $py $r;if(-not $pk.ContainsKey('torch') -or (-not $cpu -and $pk['torch'] -notlike ('*+'+$cuda)) -or ($cpu -and $pk['torch'] -match '\+cu[0-9]+$')){throw 'Установленная версия torch не соответствует выбранному CUDA/CPU.'}}
if($isComfy){
Install-Requirements $r $py (Join-Path $r 'requirements.txt');Inspect-Env $r $py (-not $cpu)
Log 'Зависимости сторонних нод пока не установлены. Их можно установить отдельно после переключения.'
}else{
$profile=Existing-ForgeProfile $r
if(-not $profile.Uv){Prepare-OriginalForge $r $py}
Log 'Остальные зависимости Forge будут установлены его штатным механизмом при запуске.'
}
}
$new=Get-EnvironmentCandidates $r $isComfy | Where-Object {$_.Python -ieq $py}|Select-Object -First 1
if(-not $new){throw 'Новое окружение не обнаружено.'}
Check-Cancel
}catch{
$failure=$_
if($same){Log "Пересоздание не завершено: $path. Старое окружение уже удалено; исправьте ошибку и повторите установку. Автоматического отката нет."}
throw $failure
}
$script:ok++
if($same){
Log "Окружение пересоздано: $path. Резервная копия не создавалась."
if($active -and $active.Python -ieq $new.Python){Log 'Активный путь и BAT запуска не изменены.';return}
}
if(Ask "Окружение создано: $name. Сделать его активным?`nАргументы запуска сохранятся. Старое окружение не удаляется."){
Set-ActiveEnvironment $r $isComfy $new
if($isComfy -and $cpu){Log 'Для CPU проверьте флаг --cpu в конструкторе аргументов.'}
if($recreate -and -not $same -and $old -and -not $old.Portable -and (Ask 'Новое окружение активировано. Удалить старое окружение?')){Remove-MaintEnvironment $entry $old}
}
}
# Explicit PyTorch switch: selected existing local venv, without recreation or activation.
function Assert-MaintTorchIdle([string]$path){
$prefix=$path.TrimEnd('\')+'\'
$running=@(Get-CimInstance Win32_Process -ErrorAction Stop | Where-Object {($_.ExecutablePath -and $_.ExecutablePath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) -or ($_.Name -match '^(pythonw?|uv)\.exe$' -and $_.CommandLine -and $_.CommandLine.IndexOf($prefix,[StringComparison]::OrdinalIgnoreCase) -ge 0)})
if($running.Count){throw 'Окружение используется запущенными процессами. Закройте сборку и её Python/CMD.'}
}
function Change-MaintTorch($entry,$e){
$r=Get-ModelRoot $entry
$valid=Get-EnvironmentCandidates $r ($entry.Kind -eq 'ComfyUI') | Where-Object {$_.Python -ieq $e.Python} | Select-Object -First 1
if(-not $valid -or $valid.Portable){throw 'Смена PyTorch доступна только для существующего venv, не для portable Python.'}
$e=$valid;$path=$e.Path;$py=$e.Python
Assert-PlainPath $path;Assert-PlainPath $py
if(-not [IO.File]::Exists((Join-Path $path 'pyvenv.cfg'))){throw 'Не найден pyvenv.cfg. Установка отменена.'}
Assert-MaintTorchIdle $path
$uv=Find-Exe 'uv'
$probe=Run-External $py @('-I','-c','import sys,struct,json; print(json.dumps({"version":".".join(map(str,sys.version_info[:3])),"prefix":sys.prefix,"base":sys.base_prefix,"bits":struct.calcsize("P")*8,"platform":sys.platform,"implementation":sys.implementation.name}))') $r -Quiet
$info=($probe.Out -join "`n") | ConvertFrom-Json
if([IO.Path]::GetFullPath([string]$info.prefix).TrimEnd('\') -ine [IO.Path]::GetFullPath($path).TrimEnd('\') -or $info.prefix -ieq $info.base -or $info.bits -ne 64 -or $info.platform -ne 'win32' -or $info.implementation -ne 'cpython'){throw 'Выбранный Python не является поддерживаемым локальным Windows x64 CPython venv.'}
$pv=[string]$info.version
if($pv -notmatch '^3\.(10|11|12|13|14|15)\.\d+$'){throw "Для Python $pv каталог версий не поддерживается."}
$before=Get-Packages $py $r
$old=@(foreach($n in @('torch','torchvision','torchaudio')){if($before.ContainsKey($n)){"$n = $($before[$n])"}else{"$n = не установлен"}})
$oldTorch=[string]$before['torch']
Log "Выбранное окружение: $path | Python $pv";foreach($line in $old){Log $line}
$defaultChannel=if($oldTorch -match '\.dev\d+'){'Nightly'}else{'Stable'}
$channel=Show-MaintChoice 'Смена PyTorch — канал' ("$path`nPython $pv | "+($old -join '; ')) @('Stable','Nightly') $false $defaultChannel
if(-not $channel){return};$nightly=$channel -eq 'Nightly'
try{$cudaList=@(Get-ChannelCudaList $nightly $true)}catch{Check-Cancel;Log ('Не удалось обновить список CUDA: '+$_.Exception.Message);$cudaList=@(Get-ChannelCudaList $nightly)}
$currentCuda=if($oldTorch -match '\+(cu\d{2,4}|cpu)$'){$Matches[1]}else{''}
$defaultCuda=if($currentCuda -and $cudaList -contains $currentCuda){$currentCuda}elseif($nightly -and $cudaList -contains 'cu132'){'cu132'}elseif($cudaList -contains 'cu130'){'cu130'}else{$cudaList[0]}
$cuda=Show-MaintChoice 'Смена PyTorch — CUDA / CPU' "Python $pv. Выберите официальный индекс PyTorch. Python и папка venv не изменятся." $cudaList $true $defaultCuda
if(-not $cuda){return};$cuda=$cuda.ToLowerInvariant();if($cuda -notmatch '^(cpu|cu\d{2,4})$'){throw 'Некорректный индекс CUDA.'}
try{$versions=@(Get-OfficialTorchVersions $pv $cuda $nightly $true)}catch{Check-Cancel;Log ('Не удалось загрузить версии PyTorch: '+$_.Exception.Message);$versions=@()}
$ver=Show-MaintChoice 'Смена PyTorch — версия' "Python $pv | $channel | $cuda. Latest — последняя совместимая версия. Можно выбрать более старую или ввести точную версию вручную." (@('Latest')+@($versions)) $true 'Latest'
if(-not $ver){return};$ver=$ver.ToLowerInvariant()
$pack='torch'
if($ver -ne 'latest'){
if($ver -notmatch '^\d+\.\d+\.\d+(?:\.dev\d+)?(?:\+(?:cpu|cu\d{2,4}))?$' -or ($ver.Contains('+') -and $ver.Split('+')[1] -ne $cuda) -or ($nightly -ne ($ver -match '\.dev\d+'))){throw 'Версия не соответствует выбранному каналу или CUDA.'}
$pack='torch=='+$ver
}
$index='https://download.pytorch.org/whl/'+$(if($nightly){'nightly/'}else{''})+$cuda
$pre=if($nightly){'allow'}else{'disallow'}
$pins=@(Resolve-TorchSelection $uv $pv $index $pre @($pack,'torchvision','torchaudio') $r)
$changed=$false;foreach($pin in $pins){$n,$v=$pin -split '==',2;if(-not $before.ContainsKey($n) -or $before[$n] -ne $v){$changed=$true}}
if(-not $changed){Log 'Выбранные версии PyTorch уже установлены. Изменений нет.';return}
# Do not uninstall first, recreate the environment, or upgrade unrelated packages globally.
$installArgs=@('--no-config','pip','install','--python',$py,'--index-url',$index,'--prerelease',$pre,'--no-build','--no-progress','--color','never')+@($pins)
Assert-MaintTorchIdle $path
$plan=Run-External $uv ($installArgs+@('--dry-run')) $r -AllowFailure
if($plan.Code -ne 0){throw 'Предварительная проверка установки в выбранное venv не прошла. Пакеты не изменены.'}
$changes=@(@($plan.Out)+@($plan.Err) | Where-Object {$_ -match '^\s*[-+~]\s+[A-Za-z0-9_.-]+'})
$preview=if($changes.Count){(@($changes | Select-Object -First 12) -join "`n")}else{'Смотрите полный план uv в журнале.'}
if($changes.Count -gt 12){$preview+="`n... Остальные изменения в журнале."}
if(-not (Ask "Сменить PyTorch в $path ?`nPython $pv`n`nСейчас:`n$($old -join "`n")`n`nБудет:`n$($pins -join "`n")`n`nПлан uv:`n$preview`n`nЗакройте сборку. Возможна несовместимость xformers, SageAttention и других ускорителей. Автоматические копии и откат не предусмотрены. Список пакетов можно экспортировать вручную. Продолжить?")){return}
Check-Cancel;Assert-MaintTorchIdle $path
# Record the previous selection in the ordinary operation log only.
Log ('Прежние версии PyTorch: '+($old -join '; '))
try{
Check-Cancel
[void](Run-External $uv $installArgs $r)
Assert-TorchSelection $r $py $pins
[void](Run-External $py @('-I','-c','import torch, torchvision, torchaudio; print("torch:",torch.__version__); print("torchvision:",torchvision.__version__); print("torchaudio:",torchaudio.__version__); print("CUDA runtime:",torch.version.cuda); print("CUDA available:",torch.cuda.is_available())') $r)
[void](Run-External $uv @('--no-config','pip','check','--python',$py) $r)
}catch{
$script:unsafeChange=$true
Log 'Смена PyTorch была начата; установка или проверка не завершилась успешно. Пакеты могли измениться. Проверьте журнал. Автоматического отката нет.'
throw
}
Log 'PyTorch изменён и проверен. Папка venv, версия Python и активное окружение не изменены. Совместимость с генерацией и ускорителями проверяется отдельно.'
$script:ok++
}
function Save-MaintPackages($entry,$e){
$r=Get-ModelRoot $entry;$p=New-Object Windows.Forms.SaveFileDialog;$p.Filter='Список пакетов (*.txt)|*.txt';$p.FileName='requirements-'+$e.Name+'.txt';$p.OverwritePrompt=$true
try{if($p.ShowDialog($form) -ne 'OK'){return};$file=$p.FileName}finally{$p.Dispose()}
$map=Get-Packages $e.Python $r;$v=Run-External $e.Python @('--version') $r -Quiet
$lines=@('# '+($v.Out -join ''),'# Installed versions only. Direct URLs and custom indexes are not captured.')+@(foreach($n in ($map.Keys|Sort-Object)){if($map[$n] -match '^[A-Za-z0-9.+!_-]+$'){"$n==$($map[$n])"}})
Write-MaintenanceText $file ($lines -join "`r`n");Log "Список пакетов: $file";$script:ok++
}
function Clear-OldLaunchers($entry){
$r=Get-ModelRoot $entry;$files=@(Get-ChildItem -LiteralPath $r -File -Force|Where-Object {$_.Name -match '^Start-ShaDar(?:-Forge)?\.bat\.(?:(?:proxy|uv)-)?[a-fA-F0-9]{32}\.bak$' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)})
if(-not $files.Count){Log 'Старых резервных BAT не найдено.';return}
if(-not (Ask "Удалить старые копии BAT, созданные менеджером ($($files.Count))?`n$($files.Name -join "`n")`nРабочий BAT останется.")){return}
foreach($f in $files){Check-Cancel;[IO.File]::Delete($f.FullName);$script:ok++};Log 'Старые копии удалены.'
}
function Restore-PreviousLauncher($entry){
$r=Get-ModelRoot $entry;$d=Get-MaintenanceDir $r
$files=@(foreach($name in @('Start-ShaDar.bat.previous','Start-ShaDar-Forge.bat.previous','settings-before-restore.zip','settings-before-undo.zip')){$p=Join-Path $d $name;if([IO.File]::Exists($p)){Assert-PlainPath $p;Get-Item -LiteralPath $p}})
if(-not $files.Count){Log 'Автоматических старых копий менеджера не найдено.';$script:skip++;return}
if(-not (Ask "Удалить только старые автоматические копии менеджера?`n$($files.FullName -join "`n")`nРучные архивы и рабочие BAT не затрагиваются.")){return}
foreach($f in $files){Check-Cancel;[IO.File]::Delete($f.FullName);Log ('Удалено: '+$f.FullName);$script:ok++}
}

function Test-SettingRelative([string]$rel,[bool]$isComfy){
if(-not $rel -or $rel -match '(^[\\/]|:|\x00|[<>"|?*]|(^|[\\/])\.\.?([\\/]|$)|[\\/]$)' -or $rel.Length -gt 220){return $false}
$rel=$rel.Replace('/','\');foreach($part in $rel.Split('\')){if(-not $part -or $part -match '[. ]$|^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)'){return $false}}
if($isComfy){return ($rel -match '^(?:extra_model_paths\.yaml|user\\[^\\]+\\comfy\.settings\.json|user\\[^\\]+\\workflows\\.+\.json|custom_nodes\\[^\\]+\\(?:(?:config|settings|ui-config|presets|favorites|history)\.json|(?:storage|settings|config)\\[^\\]+\.json))$')}
return ($rel -match '^(?:config\.json|ui-config\.json|styles\.csv|params\.txt|presets\\(?:overrides|user)\.json|extensions\\[^\\]+\\(?:(?:config|settings|ui-config|presets|favorites|history)\.json|(?:storage|settings|config)\\[^\\]+\.json))$')
}
function Get-SettingsFiles([string]$r,[bool]$isComfy){
$queue=New-Object 'System.Collections.Generic.Queue[string]'
if($isComfy){
$single=Join-Path $r 'extra_model_paths.yaml';if([IO.File]::Exists($single)){try{Assert-PlainPath $single;Get-Item -LiteralPath $single}catch{Log "Пропущена ссылка: $single"}}
$user=Join-Path $r 'user';if([IO.Directory]::Exists($user)){Assert-PlainPath $user;foreach($p in @(Get-ChildItem -LiteralPath $user -Directory -Force)){if($p.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};$f=Join-Path $p.FullName 'comfy.settings.json';if([IO.File]::Exists($f)){try{Assert-PlainPath $f;Get-Item -LiteralPath $f}catch{Log "Пропущено: $f"}};$w=Join-Path $p.FullName 'workflows';if([IO.Directory]::Exists($w)){try{Assert-PlainPath $w;$queue.Enqueue($w)}catch{Log "Пропущено: $w"}}}}
}else{
foreach($n in @('config.json','ui-config.json','styles.csv','params.txt','presets\overrides.json','presets\user.json')){$p=Join-Path $r $n;if([IO.File]::Exists($p)){try{Assert-PlainPath $p;Get-Item -LiteralPath $p}catch{Log "Пропущено: $p"}}}
$ex=Join-Path $r 'extensions';if([IO.Directory]::Exists($ex)){Assert-PlainPath $ex;foreach($d in @(Get-ChildItem -LiteralPath $ex -Directory -Force)){if($d.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};foreach($n in @('config.json','settings.json','ui-config.json','presets.json','favorites.json','history.json')){$p=Join-Path $d.FullName $n;if([IO.File]::Exists($p)){try{Assert-PlainPath $p;Get-Item -LiteralPath $p}catch{Log "Пропущено: $p"}}}}}
}
if($isComfy){$ex=Join-Path $r 'custom_nodes';if([IO.Directory]::Exists($ex)){Assert-PlainPath $ex;foreach($d in @(Get-ChildItem -LiteralPath $ex -Directory -Force)){if($d.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};foreach($n in @('config.json','settings.json','ui-config.json','presets.json','favorites.json','history.json')){$p=Join-Path $d.FullName $n;if([IO.File]::Exists($p)){Assert-PlainPath $p;Get-Item -LiteralPath $p}}}}}
$extRoot=Join-Path $r $(if($isComfy){'custom_nodes'}else{'extensions'});if([IO.Directory]::Exists($extRoot)){Assert-PlainPath $extRoot;foreach($d in @(Get-ChildItem -LiteralPath $extRoot -Directory -Force)){if($d.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};foreach($name in @('storage','settings','config')){$sub=Join-Path $d.FullName $name;if([IO.Directory]::Exists($sub)){try{Assert-PlainPath $sub;foreach($f in @(Get-ChildItem -LiteralPath $sub -File -Filter '*.json' -Force)){if(-not ($f.Attributes -band [IO.FileAttributes]::ReparsePoint)){$f}}}catch{Log ('Пропущено: '+$sub)}}}}}
while($queue.Count){Check-Cancel;[Windows.Forms.Application]::DoEvents();$d=$queue.Dequeue();foreach($f in @(Get-ChildItem -LiteralPath $d -Force)){if($f.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};if($f.PSIsContainer){$queue.Enqueue($f.FullName)}elseif($f.Extension -ieq '.json'){$f}}}
}
function Remove-SecretFields($obj){
if($null -eq $obj){return $null}
if($obj -is [System.Management.Automation.PSCustomObject]){
$out=[ordered]@{};foreach($p in $obj.PSObject.Properties){if($p.Name -match '(?i)(password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token|refresh[_-]?token|credential|cookie|authorization|^token$)'){continue};$out[$p.Name]=Remove-SecretFields $p.Value};return $out
}
if($obj -is [array]){$a=@(foreach($i in $obj){,$(Remove-SecretFields $i)});return ,$a}
return $obj
}
function Get-ArchiveLinks([string]$r){
$q=New-Object 'System.Collections.Generic.Queue[string]'
foreach($rel in @('models','embeddings')){$p=Join-Path $r $rel;if([IO.Directory]::Exists($p)){try{Assert-PlainPath $p;$q.Enqueue($p)}catch{Log "Ссылка верхнего уровня пропущена: $p"}}}
while($q.Count){Check-Cancel;[Windows.Forms.Application]::DoEvents();$dir=$q.Dequeue();foreach($child in @(Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue)){
if($child.Name -like '*.shadar-backup-*'){continue}
if($child.Attributes -band [IO.FileAttributes]::ReparsePoint){
$rel=$child.FullName.Substring($r.Length).TrimStart('\');if($rel -notmatch '^(?:models\\[^\\]+\\.+|embeddings\\.+)$'){continue}
try{if($child.LinkType -in @('Junction','SymbolicLink')){[pscustomobject]@{Relative=$rel;Target=(Get-PhysicalFolder $child.FullName)}}}catch{Log "Не читается ссылка: $($child.FullName)"}
}else{$q.Enqueue($child.FullName)}
}}
}
function Add-ZipText($zip,[string]$name,[string]$value){
$entry=$zip.CreateEntry($name,[IO.Compression.CompressionLevel]::Optimal);$stream=$entry.Open();$writer=New-Object IO.StreamWriter($stream,$utf8)
try{$writer.Write($value)}finally{$writer.Dispose()}
}
function Read-ZipText($entry){
if($entry.Length -gt 16MB){throw "Слишком большой файл архива: $($entry.FullName)"}
$reader=New-Object IO.StreamReader($entry.Open(),[Text.Encoding]::UTF8,$true)
try{$sb=New-Object Text.StringBuilder;$buffer=New-Object char[] 8192;while(($n=$reader.Read($buffer,0,$buffer.Length)) -gt 0){if(($sb.Length+$n) -gt 16MB){throw 'Содержимое ZIP превышает лимит.'};[void]$sb.Append($buffer,0,$n)};return $sb.ToString()}finally{$reader.Dispose()}
}
function Get-SettingCategory([string]$rel){
if($rel -match '(?i)^extra_model_paths\.yaml$'){return 'Links'}
if($rel -match '(?i)\\workflows\\'){return 'Workflows'}
if($rel -match '(?i)(^styles\.csv$|^params\.txt$|\\(?:favorites|history)\.json$)'){return 'Prompts'}
if($rel -match '(?i)^(?:extensions|custom_nodes)\\'){return 'Extensions'}
return 'Core'
}
function Choose-ArchiveCategories([string]$title,[bool]$restoring=$false,[bool]$isComfy=$false,[string[]]$available=@()){
$script:settingsDialogAccepted=$false
$keys=@('Core','Extensions','Workflows','Prompts','Launcher','Links','Metadata')
$names=@('Основные настройки интерфейса и пресеты','Настройки расширений / нод (известные JSON)','Рабочие процессы ComfyUI','Стили, последний промт, история / избранное','Аргументы BAT запуска','Ссылки на модели / пути моделей','Версии ядра / расширений и список Python-пакетов (справочно)')
$pairs=@(for($j=0;$j -lt $keys.Count;$j++){if(($isComfy -or $keys[$j] -ne 'Workflows') -and (-not $available.Count -or $available -contains $keys[$j])){[pscustomobject]@{Key=$keys[$j];Name=$names[$j]}}});$keys=@($pairs.Key);$names=@($pairs.Name)
$d=New-Object Windows.Forms.Form;$d.Text=$title;$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(700,340);$d.FormBorderStyle='FixedDialog';$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$hint=New-Object Windows.Forms.Label;$hint.Text='Выберите нужные категории. Модели, результаты генераций и сами venv не включаются. Файлы могут содержать личные данные, включая токены.';$hint.SetBounds(14,10,672,55);$d.Controls.Add($hint)
$list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(14,68,672,210);$list.CheckOnClick=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
for($i=0;$i -lt $keys.Count;$i++){[void]$list.Items.Add($names[$i],($restoring -or $keys[$i] -ne 'Prompts'))}
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одной';$all.SetBounds(14,290,170,34);$d.Controls.Add($all);$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$ok=New-Object Windows.Forms.Button;$ok.Text='Продолжить';$ok.SetBounds(400,290,140,34);$ok.DialogResult='OK';$d.AcceptButton=$ok;$d.Controls.Add($ok)
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(550,290,136,34);$no.DialogResult='Cancel';$d.CancelButton=$no;$d.Controls.Add($no)
try{if($d.ShowDialog($form) -ne 'OK'){return};$script:settingsDialogAccepted=$true;foreach($i in $list.CheckedIndices){$keys[$i]}}finally{$d.Dispose()}
}
function Get-ArchiveManifest($entry,[string[]]$categories){
$r=Get-ModelRoot $entry;$isComfy=$entry.Kind -eq 'ComfyUI';$environment=Get-ActiveEnvironment $r $isComfy
$manifest=[ordered]@{Format='ShaDar-settings-1';Kind=$entry.Kind;Date=(Get-Date -Format 'o');Core=$null;Python='';Packages=$null;Launcher=$null;NativeLauncher=$null;Extensions=@();Links=@()}
$git=Try-Exe 'git';if($categories -contains 'Metadata' -and $git -and (Test-Path -LiteralPath (Join-Path $r '.git'))){try{$manifest.Core=Get-CoreState $git $r}catch{Check-Cancel;Log ('Git: '+$_.Exception.Message)}}
if($categories -contains 'Metadata' -and $environment){try{$manifest.Python=((Run-External $environment.Python @('--version') $r -Quiet).Out -join '').Trim();$manifest.Packages=Get-Packages $environment.Python $r}catch{Check-Cancel;Log ('Не удалось снять список пакетов: '+$_.Exception.Message)}}
$bat=Get-LauncherFile $r $isComfy
if($categories -contains 'Launcher' -and [IO.File]::Exists($bat)){try{$useUv=if($isComfy){$false}else{(Existing-ForgeProfile $r).Uv};$a=Read-LauncherArguments $bat $isComfy $useUv;$a.Extra=Join-ArgumentText @(Split-ArgumentText $a.Extra | Where-Object {$_.Flag -notmatch '(?i)(auth|token|password|credential|secret|api[-_]?key)'});$manifest.Launcher=$a}catch{Log ('Аргументы BAT не включены: '+$_.Exception.Message)}}
if(-not $isComfy -and $categories -contains 'Launcher'){
 $native=Join-Path $r 'webui-user.bat'
 if([IO.File]::Exists($native)){
  try{
   $a=Read-NativeForgeArguments $native
   $extra=Join-ArgumentText @(Split-ArgumentText $a.Extra | Where-Object {$_.Flag -notmatch '(?i)(auth|token|password|credential|secret|api[-_]?key)'})
   $manifest.NativeLauncher=[ordered]@{Port=$a.Port;HasPort=$a.HasPort;Extra=$extra;NoProxy=$a.NoProxy}
   Log 'В архив: аргументы webui-user.bat'
  }catch{Log ('Аргументы родного BAT не включены: '+$_.Exception.Message)}
 }
}
$extRoot=Join-Path $r $(if($isComfy){'custom_nodes'}else{'extensions'})
if($categories -contains 'Metadata' -and [IO.Directory]::Exists($extRoot)){Assert-PlainPath $extRoot;foreach($d in @(Get-ChildItem -LiteralPath $extRoot -Directory -Force)){Check-Cancel;if($d.Attributes -band [IO.FileAttributes]::ReparsePoint){continue};$commit='';if($git -and (Test-Path -LiteralPath (Join-Path $d.FullName '.git'))){try{$commit=(Get-CoreState $git $d.FullName).Commit}catch{Check-Cancel}};$manifest.Extensions+= [pscustomobject]@{Name=$d.Name;Commit=$commit}}}
if($categories -contains 'Links'){$manifest.Links=@(Get-ArchiveLinks $r)};return $manifest
}
function Write-SettingsArchive($entry,[string]$file,[string[]]$categories=@('Core','Extensions','Workflows','Prompts','Launcher','Links','Metadata')){
Add-Type -AssemblyName System.IO.Compression;Add-Type -AssemblyName System.IO.Compression.FileSystem
$r=Get-ModelRoot $entry;$isComfy=$entry.Kind -eq 'ComfyUI';$manifest=Get-ArchiveManifest $entry $categories
$files=@(Get-SettingsFiles $r $isComfy);$total=0L;$n=0
Assert-PlainPath $file;$tmp=$file+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{
$stream=[IO.File]::Open($tmp,[IO.FileMode]::CreateNew);$zip=$null
try{$zip=New-Object IO.Compression.ZipArchive($stream,[IO.Compression.ZipArchiveMode]::Create,$false)
foreach($f in $files){Check-Cancel;[Windows.Forms.Application]::DoEvents();$rel=$f.FullName.Substring($r.Length).TrimStart('\');if(-not (Test-SettingRelative $rel $isComfy) -or $categories -notcontains (Get-SettingCategory $rel)){continue};Assert-PlainPath $f.FullName
$z=$zip.CreateEntry(('settings/'+$rel.Replace('\','/')),[IO.Compression.CompressionLevel]::Optimal);$out=$z.Open();$inputFile=[IO.File]::OpenRead($f.FullName);try{$inputFile.CopyTo($out)}finally{$inputFile.Dispose();$out.Dispose()};$total+=$f.Length;$n++;Log ('В архив: '+$rel)
}
Add-ZipText $zip 'manifest.json' (ConvertTo-Json -InputObject $manifest -Depth 12)
}finally{if($zip){$zip.Dispose()};$stream.Dispose()}
Check-Cancel;if([IO.File]::Exists($file)){[IO.File]::Replace($tmp,$file,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$file)}
Log "Архив: $file. Файлов настроек: $n. Модели и venv не включены."
}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Merge-SettingJson($dest,$src){
if($dest -isnot [System.Management.Automation.PSCustomObject] -or $src -isnot [System.Management.Automation.PSCustomObject]){return ,$dest}
$out=[ordered]@{};foreach($p in $dest.PSObject.Properties){$out[$p.Name]=$p.Value}
foreach($p in $src.PSObject.Properties){if(-not $out.Contains($p.Name)){$out[$p.Name]=$p.Value}elseif($out[$p.Name] -is [System.Management.Automation.PSCustomObject] -and $p.Value -is [System.Management.Automation.PSCustomObject]){$out[$p.Name]=Merge-SettingJson $out[$p.Name] $p.Value}}
return $out
}
function Preserve-LocalSecretFields($local,$incoming){
if($local -isnot [System.Management.Automation.PSCustomObject] -or $incoming -isnot [System.Management.Automation.PSCustomObject]){return ,$incoming}
$out=[ordered]@{};foreach($p in $incoming.PSObject.Properties){$out[$p.Name]=$p.Value}
foreach($p in $local.PSObject.Properties){
if($p.Name -match '(?i)(password|passwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token|refresh[_-]?token|credential|cookie|authorization|^token$)'){$out[$p.Name]=$p.Value;continue}
if($out.Contains($p.Name) -and $p.Value -is [System.Management.Automation.PSCustomObject] -and $out[$p.Name] -is [System.Management.Automation.PSCustomObject]){$out[$p.Name]=Preserve-LocalSecretFields $p.Value $out[$p.Name]}
};return $out
}
function Restore-SettingsArchive($entry,[string]$file){
Add-Type -AssemblyName System.IO.Compression;Add-Type -AssemblyName System.IO.Compression.FileSystem
$r=Get-ModelRoot $entry;$isComfy=$entry.Kind -eq 'ComfyUI'
$zip=[IO.Compression.ZipFile]::OpenRead($file)
try{
if(@($zip.Entries|Where-Object {$_.FullName -ieq 'manifest.json'}).Count -ne 1){throw 'Нужен ровно один manifest.json.'};$m=$zip.GetEntry('manifest.json');if(-not $m){throw 'Не найден manifest.json ShaDar.'};$manifest=ConvertFrom-Json (Read-ZipText $m)
if($manifest.Format -ne 'ShaDar-settings-1' -or $manifest.Kind -notin @('ComfyUI','Forge Neo','Forge Classic','Forge original','Forge Neo (torch)','Forge (не определён)') -or ($manifest.Kind -eq 'ComfyUI') -ne $isComfy){throw 'Неподдерживаемый архив или несовместимый тип сборки.'}
$plan=@();$total=0L;$seen=@{}
foreach($z in $zip.Entries){if($z.FullName -eq 'manifest.json'){continue};if($z.FullName -notlike 'settings/*'){throw 'Неизвестный путь в архиве.'};$rel=$z.FullName.Substring(9).Replace('/','\');if(-not (Test-SettingRelative $rel $isComfy) -or $seen.ContainsKey($rel)){throw "Недопустимый или повторный путь: $rel"};$seen[$rel]=$true
$total+=$z.Length;$dest=Join-Path $r $rel;Assert-PlainPath $dest
if($rel -match '^((?:extensions|custom_nodes)\\[^\\]+)\\' -and -not [IO.Directory]::Exists((Join-Path $r $Matches[1]))){Log "Расширение не установлено, пропущено: $rel";$script:skip++;continue}
$plan+=[pscustomobject]@{Entry=$z;Relative=$rel;Dest=$dest}
}
$categories=@(Choose-ArchiveCategories 'Что восстановить?' $true $isComfy @('Core','Extensions','Workflows','Prompts','Launcher','Links'));if(-not $categories.Count){return}
$plan=@($plan|Where-Object {$categories -contains (Get-SettingCategory $_.Relative)})
$mode=Show-MaintChoice 'Восстановление настроек' "Источник: $($manifest.Kind). Файлов: $($plan.Count).`nОбъединить — сохранить имеющиеся значения JSON и добавить недостающие. Заменить — перезаписать выбранные файлы. Код и пакеты не меняются." @('Объединить (сохранить существующее)','Заменить файлы настроек')
if(-not $mode){return};$replace=$mode -eq 'Заменить файлы настроек'
$selectedBytes=0L;foreach($p in $plan){$selectedBytes+=$p.Entry.Length}
if(-not (Ask "Закройте целевую сборку. Восстановить настройки в $r?`nОбъём распакованных выбранных файлов: $([Math]::Round($selectedBytes/1MB,2)) МБ.`nФайлы могут содержать токены и абсолютные пути. Проверьте доверие к архиву. Автоматический архив не создаётся.")){return}
foreach($p in $plan){Check-Cancel;[Windows.Forms.Application]::DoEvents();try{
Assert-PlainPath $p.Dest
if([IO.File]::Exists($p.Dest) -and -not $replace){
if($p.Relative -notmatch '\.json$' -or $p.Relative -match '(?i)\\workflows\\'){Log "Сохранён существующий файл: $($p.Relative)";$script:skip++;continue}
Invoke-SettingsMerge $r $isComfy $p.Dest $file $p.Entry.FullName
}else{
[void][IO.Directory]::CreateDirectory((Split-Path -Parent $p.Dest));$inputFile=$p.Entry.Open();try{Write-SettingsStream $p.Dest $inputFile $p.Entry.Length}finally{$inputFile.Dispose()}
}
Log ('Восстановлен: '+$p.Relative);$script:ok++
}catch{Check-Cancel;$script:bad++;Log ('Ошибка '+$p.Relative+': '+$_.Exception.Message)}}
if($categories -contains 'Launcher' -and $manifest.Launcher -and (Ask $(if($isComfy){'Также восстановить аргументы Start-ShaDar.bat из архива?'}else{'Восстановить аргументы Start-ShaDar-Forge.bat из архива? Родной webui-user.bat не изменится.'}))){
$active=Get-ActiveEnvironment $r $isComfy
if(-not $active){Log 'Аргументы пропущены: Python не найден.';$script:skip++}
else{
$a=$manifest.Launcher;$port=0;if(-not [int]::TryParse([string]$a.Port,[ref]$port) -or $port -lt 1 -or $port -gt 65535){throw 'Недопустимый порт архива.'}
$catalog=Get-ArgumentCatalog $r $active.Python $isComfy;$unknown=@(Test-ArgumentSelection ([string]$a.Extra) $catalog $isComfy ([bool]$a.Cpu));if($unknown.Count -and -not (Ask ('Неизвестные этой сборке аргументы: '+($unknown -join ', ')+'. Восстановить BAT?'))){Log 'Аргументы пропущены.';$script:skip++;return}
if($isComfy){$old=@($portBox.Value,$autoBrowser.Checked,$launchCpu.Checked,$launchArgs.Text);try{$portBox.Value=$port;$autoBrowser.Checked=[bool]$a.Browser;$launchCpu.Checked=[bool]$a.Cpu;$launchArgs.Text=[string]$a.Extra;[void](Make-Launcher $r $active.Python $launchCpu.Checked -Confirmed);$script:ok++;Log 'Аргументы ComfyUI восстановлены.'}finally{$portBox.Value=$old[0];$autoBrowser.Checked=$old[1];$launchCpu.Checked=$old[2];$launchArgs.Text=$old[3]}}
else{$old=@($forgePort.Value,$forgeBrowser.Checked,$forgeFlags.Text,$forgeNoProxy.Checked);try{$forgePort.Value=$port;$forgeBrowser.Checked=[bool]$a.Browser;$forgeFlags.Text=[string]$a.Extra;$forgeNoProxy.Checked=if($null -eq $a.NoProxy){$true}else{[bool]$a.NoProxy};if(Make-ForgeLauncher $r (Existing-ForgeProfile $r).Uv -Confirmed -ExactArguments:([bool]$a.UvExplicit)){$script:ok++;Log 'Аргументы Forge восстановлены.'}else{$script:skip++;Log 'Восстановление BAT отменено.'}}finally{$forgePort.Value=$old[0];$forgeBrowser.Checked=$old[1];$forgeFlags.Text=$old[2];$forgeNoProxy.Checked=$old[3]}}
}
}
if(-not $isComfy -and $categories -contains 'Launcher' -and $manifest.NativeLauncher -and (Ask 'Восстановить аргументы родного webui-user.bat из архива? Остальные строки BAT сохранятся.')){
 try{
  Check-Cancel
  $native=Join-Path $r 'webui-user.bat'
  $original=Read-NativeForgeArguments $native
  $a=$manifest.NativeLauncher
  $port=0
  if($a.HasPort -isnot [bool] -or $a.NoProxy -isnot [bool] -or -not [int]::TryParse([string]$a.Port,[ref]$port) -or $port -lt 1 -or $port -gt 65535){throw 'Некорректные данные родного BAT в архиве.'}
  $active=Get-ActiveEnvironment $r $false
  if(-not $active){throw 'Python выбранной сборки не найден.'}
  $catalog=Get-ArgumentCatalog $r $active.Python $false
  $extra=[string]$a.Extra
  $unknown=@(Test-ArgumentSelection $extra $catalog $false $false $true)
  if($unknown.Count -and -not (Ask ('Неизвестные этой сборке аргументы: '+($unknown -join ', ')+'. Восстановить родной BAT?'))){Log 'Аргументы родного BAT пропущены.';$script:skip++}
  else{
   $argsText=if($a.HasPort){("--port $port "+$extra).Trim()}else{$extra.Trim()}
   if(Write-NativeForgeArguments $native $original.NativeLine $argsText $a.NoProxy){$script:ok++;Log 'Аргументы родного webui-user.bat восстановлены.'}
  }
 }catch{Check-Cancel;Log ('Ошибка восстановления родного BAT: '+$_.Exception.Message);$script:bad++}
}
if($categories -contains 'Links' -and @($manifest.Links|Where-Object {$_}).Count -and (Ask 'Воссоздать ссылки на модели? Будут использованы исходные абсолютные пути; отсутствующие цели и занятые папки пропускаются.')){
foreach($l in $manifest.Links){Check-Cancel;try{$rel=[string]$l.Relative;if($rel -notmatch '^(?:models\\[^\\]+\\.+|embeddings\\.+)$' -or $rel -match '(?:^|\\)\.\.?(?:\\|$)|[:/<>"|?*]|\x00'){throw 'Неподдерживаемый путь ссылки.'};$parts=$rel.Split('\');foreach($part in $parts){if(-not $part -or $part -match '[. ]$|^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)'){throw 'Небезопасное имя ссылки.'}};$target=[string]$l.Target;if(-not [IO.Directory]::Exists($target)){throw 'Цель недоступна.'};Add-ModelChildLink (Join-Path $r $rel) $target}catch{Log ('Ссылка пропущена: '+$_.Exception.Message);$script:skip++}}
}
Log 'Восстановление завершено. Версии ядра, расширений и список пакетов в manifest.json — только информация, автоматически не устанавливаются.'
}finally{$zip.Dispose()}
}
function Save-SettingsDialog($entry){
$p=New-Object Windows.Forms.SaveFileDialog;$p.Filter='Архив ShaDar (*.zip)|*.zip';$p.FileName=('ShaDar-settings-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.zip');$p.OverwritePrompt=$true
try{if($p.ShowDialog($form) -ne 'OK'){return};$file=$p.FileName}finally{$p.Dispose()}
if(-not (Ask 'Создать ZIP настроек, рабочих процессов, списка пакетов, ссылок и аргументов? Файлы копируются без изменений и могут содержать токены, пароли, промты и пути. Храните архив локально.')){return}
$categories=@(Choose-ArchiveCategories 'Содержимое архива' $false ($entry.Kind -eq 'ComfyUI'));if(-not $categories.Count){return};Write-SettingsArchive $entry $file $categories;$script:ok++
}
function Open-SettingsDialog($entry){
$p=New-Object Windows.Forms.OpenFileDialog;$p.Filter='Архив ShaDar (*.zip)|*.zip';$p.CheckFileExists=$true
try{if($p.ShowDialog($form) -ne 'OK'){return};$file=$p.FileName}finally{$p.Dispose()}
Restore-SettingsArchive $entry $file
}
function Write-SettingsBytes([string]$dest,[byte[]]$bytes){
Assert-PlainPath $dest
$tmp=$dest+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{[IO.File]::WriteAllBytes($tmp,$bytes);if([IO.File]::Exists($dest)){[IO.File]::Replace($tmp,$dest,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$dest)}}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Write-SettingsStream([string]$dest,[IO.Stream]$inputFile,[long]$expected){
Assert-PlainPath $dest
$tmp=$dest+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
try{
$output=[IO.File]::Open($tmp,[IO.FileMode]::CreateNew)
try{$buffer=New-Object byte[] (1024*1024);$written=0L;while(($n=$inputFile.Read($buffer,0,$buffer.Length)) -gt 0){Check-Cancel;$written+=$n;if($written -gt $expected){throw 'Размер данных превышает заявленный.'};$output.Write($buffer,0,$n);[Windows.Forms.Application]::DoEvents()};if($written -ne $expected){throw 'Размер файла изменился или архив повреждён.'}}finally{$output.Dispose()}
Check-Cancel;if([IO.File]::Exists($dest)){[IO.File]::Replace($tmp,$dest,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$dest)}
}finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function Invoke-SettingsMerge([string]$r,[bool]$isComfy,[string]$dest,[string]$source,[string]$member=''){
$envInfo=Get-ActiveEnvironment $r $isComfy;if(-not $envInfo){throw 'Для объединения JSON нужен Python целевой сборки. Выберите замену файлов или создайте venv.'}
$code=@'
import json, sys, os, tempfile, zipfile
from pathlib import Path
p, src, member = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
def unique(pairs):
    d = {}
    for k, v in pairs:
        if k in d: raise ValueError('duplicate JSON key: ' + k)
        d[k] = v
    return d
def merge(a, b):
    if not isinstance(a, dict) or not isinstance(b, dict): return a
    for k,v in b.items():
        if k not in a: a[k] = v
        elif isinstance(a[k], dict) and isinstance(v, dict): merge(a[k], v)
    return a
if member:
    with zipfile.ZipFile(src) as z: raw = z.read(member)
else: raw = src.read_bytes()
a = json.loads(p.read_bytes(), object_pairs_hook=unique)
b = json.loads(raw, object_pairs_hook=unique)
if p.name.lower() == 'user.json' and p.parent.name.lower() == 'presets' and member.replace(chr(92), '/').lower() == 'settings/presets/user.json':
    if isinstance(a, dict): a = [a]
    if isinstance(b, dict): b = [b]
    if not isinstance(a, list) or not isinstance(b, list): raise ValueError('invalid user presets')
    if any(not isinstance(x, dict) or not isinstance(x.get('name'), str) for x in a+b): raise ValueError('invalid user preset')
    names = {x['name'] for x in a}
    for x in b:
        if x['name'] not in names:
            a.append(x)
            names.add(x['name'])
    merged = a
else:
    if not isinstance(a, dict) or not isinstance(b, dict): raise ValueError('merge requires JSON objects')
    merged = merge(a,b)
data = json.dumps(merged, ensure_ascii=False, indent=2, allow_nan=False).encode('utf-8')
fd, tmp = tempfile.mkstemp(prefix='.shadar-', suffix='.tmp', dir=p.parent)
try:
    with os.fdopen(fd, 'wb') as f: f.write(data)
    os.replace(tmp, p)
finally:
    if os.path.exists(tmp): os.unlink(tmp)
'@
[void](Run-External $envInfo.Python @('-I','-c',$code,$dest,$source,$member) $r)
}
function Get-TransferExtensions($source,$entry){
$src=Get-ModelRoot $source;$dst=Get-ModelRoot $entry;$name=if($entry.Kind -eq 'ComfyUI'){'custom_nodes'}else{'extensions'}
$base=Join-Path $src $name;$out=Join-Path $dst $name
Assert-PlainPath $base;Assert-PlainPath $out
if(-not [IO.Directory]::Exists($base)){return}
foreach($d in @(Get-ChildItem -LiteralPath $base -Directory -Force)){
Check-Cancel;if($d.Name.StartsWith('.') -or $d.Name -eq '__pycache__' -or ($d.Attributes -band [IO.FileAttributes]::ReparsePoint)){continue}
$target=Join-Path $out $d.Name
if([IO.Directory]::Exists($target)){Assert-PlainPath $target;[pscustomobject]@{Name=$d.Name;Source=$d.FullName;Dest=$target;Exists=$true};continue}
[pscustomobject]@{Name=$d.Name;Source=$d.FullName;Dest=$target;Exists=$false}
}
}
function Choose-TransferFiles($plan,[string]$src,[string]$dst,[string]$title='Файлы для переноса',[string]$hintText=''){
$d=New-Object Windows.Forms.Form;$d.Text=$title;$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(900,510);$d.BackColor=$bg;$d.ForeColor=$fg;$d.Font=$form.Font
$hint=New-Object Windows.Forms.Label;$hint.Text=if($hintText){$hintText}else{"Источник: $src`nНазначение: $dst"};$hint.SetBounds(12,10,876,52);$d.Controls.Add($hint)
$list=New-Object Windows.Forms.CheckedListBox;$list.SetBounds(12,68,876,378);$list.CheckOnClick=$true;$list.HorizontalScrollbar=$true;$list.BackColor=$panelColor;$list.ForeColor=$fg;$d.Controls.Add($list)
foreach($p in $plan){[void]$list.Items.Add($p.Relative,$true)}
$all=New-Object Windows.Forms.Button;$all.Text='Все / ни одного';$all.SetBounds(12,461,170,34);$d.Controls.Add($all);$all.Add_Click({$v=$list.CheckedItems.Count -ne $list.Items.Count;for($i=0;$i -lt $list.Items.Count;$i++){$list.SetItemChecked($i,$v)}}.GetNewClosure())
$yes=New-Object Windows.Forms.Button;$yes.Text='Продолжить';$yes.SetBounds(600,461,140,34);$yes.DialogResult='OK';$d.Controls.Add($yes);$d.AcceptButton=$yes
$no=New-Object Windows.Forms.Button;$no.Text='Отмена';$no.SetBounds(750,461,138,34);$no.DialogResult='Cancel';$d.Controls.Add($no);$d.CancelButton=$no
try{if($d.ShowDialog($form) -ne 'OK'){return [pscustomobject]@{Accepted=$false;Items=@()}};return [pscustomobject]@{Accepted=$true;Items=@(foreach($i in $list.CheckedIndices){$plan[$i]})}}finally{$d.Dispose()}
}
function Get-TransferOrigin([string]$git,[string]$source){
if(-not $git -or -not (Test-Path -LiteralPath (Join-Path $source '.git'))){return $null}
try{
Assert-GitRoot $git $source
$remote=Run-External $git @('-C',$source,'remote','get-url','origin') $source -Quiet -AllowFailure
$url=($remote.Out -join '').Trim()
# Never run untrusted file://, ext::, SSH command strings or credential-bearing URLs.
if($remote.Code -eq 0 -and $url -match '^https://github\.com/[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9_.-]+/?$'){return $url}
if($remote.Code -eq 0 -and $url -match '^git@github\.com:([A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9_.-]+)$'){return ('https://github.com/'+$Matches[1])}
}catch{Check-Cancel;Log ('Не удалось определить origin: '+$source)}
return $null
}

function Invoke-TransferHelper([string]$py,[string]$root,[string]$helper,[string]$mode,[string]$source,[string]$target,[bool]$flag){
$answer=if($flag){'yes'}else{'no'}
$result=Run-External $py @('-I','-S',$helper,$mode,$source,$target,$answer) $root -Quiet
foreach($line in $result.Out){Log $line}
if($result.Out -notcontains 'SHADAR_TRANSFER_OK'){throw 'Нет подтверждения операции переноса.'}
}

function Transfer-MaintSettings($entry){
$isComfy=$entry.Kind -eq 'ComfyUI'
$mode=Show-MaintChoice 'Перенос расширений и нод' 'Выберите тип переноса. Целевая сборка выбирается в разделе управления. Настройки ядра, модели, BAT и venv не переносятся.' @('Только расширения Forge','Расширения Forge + их настройки','Кастомные ноды ComfyUI') $false $(if($isComfy){'Кастомные ноды ComfyUI'}else{'Только расширения Forge'})
if(-not $mode){return}
if(($mode -eq 'Кастомные ноды ComfyUI') -ne $isComfy){throw 'Выберите целевую сборку соответствующего типа в верхнем списке.'}
$withSettings=$mode -eq 'Расширения Forge + их настройки'
$source=Choose-LinkSource $entry -Settings
if(-not $source){return}
$src=Get-ModelRoot $source;$dst=Get-ModelRoot $entry
if($src -ieq $dst -or $src.StartsWith($dst.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase) -or $dst.StartsWith($src.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw 'Источник и назначение совпадают или вложены друг в друга.'}
if(($source.Kind -eq 'ComfyUI') -ne $isComfy){throw 'Перенос между Forge и ComfyUI не поддерживается.'}
if($source.Kind -ne $entry.Kind -and -not (Ask 'Разные варианты Forge. Совместимость расширений не гарантируется. Продолжить?')){return}
$envInfo=Get-ActiveEnvironment $dst $isComfy
if(-not $envInfo -or -not [IO.File]::Exists($envInfo.Python)){throw 'Python целевой сборки не найден. Сначала подготовьте окружение.'}
if(-not (Get-Packages $envInfo.Python $dst).ContainsKey('torch')){throw 'В целевом окружении нет PyTorch. Сначала подготовьте его.'}
$extensions=@(Get-TransferExtensions $source $entry)
if(-not $extensions.Count){Log 'Нет доступных расширений или нод.';$script:skip++;return}
$paths=@(Choose-Nodes @($extensions.Source) 'Выберите расширения / кастомные ноды для переноса')
$selected=@($extensions|Where-Object {$paths -contains $_.Source})
if(-not $selected.Count){return}
$git=Try-Exe 'git'
$plan=@()
foreach($x in $selected){
Check-Cancel
$origin=Get-TransferOrigin $git $x.Source
$choices=@('Копировать из исходной сборки')
if($origin){$choices+=@('Скачать свежую версию с Git')}
$choices+=@('Пропустить')
$hint=if($origin){"$($x.Name)`n$origin"}else{"$($x.Name)`nДоступно локальное копирование (нет поддерживаемого GitHub origin)."}
$method=Show-MaintChoice 'Способ установки компонента' $hint $choices $false 'Копировать из исходной сборки'
if(-not $method){return}
if($method -eq 'Пропустить'){continue}
$replace=$false
if(Test-Path -LiteralPath $x.Dest){
if(-not [IO.Directory]::Exists($x.Dest)){Log ('Путь занят файлом, пропущено: '+$x.Name);$script:skip++;continue}
if(-not (Ask "Компонент уже установлен: $($x.Name).`nЗаменить его? При замене прежняя папка удаляется без резервной копии. Нет — пропустить.")){$script:skip++;continue}
$replace=$true
}
$plan+=[pscustomobject]@{Item=$x;Origin=$origin;Fresh=($method -eq 'Скачать свежую версию с Git');Replace=$replace}
}
if(-not $plan.Count){return}
if(-not (Ask "Закройте обе сборки.`nИсточник: $src`nНазначение: $dst`nКомпонентов: $($plan.Count).`nРежим: $mode`nЗависимости будут установлены в Python назначения с защитой PyTorch. Устанавливайте только доверенные компоненты.")){return}
$payload=@'
import os
import shutil
import stat
import sys
from pathlib import Path

CONFIG_FILES = {"config.json", "settings.json", "ui-config.json", "presets.json",
                "favorites.json", "history.json"}
CONFIG_DIRS = {"storage", "settings", "config"}
SKIP_DIRS = {"__pycache__", ".pytest_cache", ".mypy_cache", ".ruff_cache",
             "venv", ".venv", "node_modules"}
# Ignore only known local configuration in the no-settings mode.
def setting(rel):
    parts = rel.parts
    return ((len(parts) == 1 and parts[0].lower() in CONFIG_FILES)
            or (len(parts) >= 2 and parts[0].lower() in CONFIG_DIRS
                and rel.suffix.lower() == ".json"))

def plain(p):
    for q in (p, *p.parents):
        try:
            st = q.lstat()
        except FileNotFoundError:
            continue
        if stat.S_ISLNK(st.st_mode) or getattr(st, "st_file_attributes", 0) & 0x400:
            raise ValueError(f"Linked path is not copied: {q}")

def walk(root, settings_only=False):
    plain(root)
    if not root.is_dir():
        raise ValueError(f"Missing component: {root}")
    for parent, dirs, files in os.walk(root, followlinks=False):
        parent = Path(parent)
        rel = parent.relative_to(root)
        for name in list(dirs):
            path = parent / name
            if name.lower() in SKIP_DIRS or name.lower().startswith("venv-") or (settings_only and (name == ".git" or (not rel.parts and name.lower() not in CONFIG_DIRS))):
                dirs.remove(name)
                continue
            plain(path)
            if name == ".git" and rel.parts:
                raise ValueError(f"Nested Git directory: {path}")
            if (path / "pyvenv.cfg").is_file():
                dirs.remove(name)
        for name in files:
            path = parent / name
            relative = path.relative_to(root)
            if settings_only and not setting(relative):
                continue
            plain(path)
            if name == ".git":
                raise ValueError("Git worktree pointer cannot be copied safely; choose fresh Git")
            if not path.is_file():
                raise ValueError(f"Not a regular file: {path}")
            # Shared Git object databases / worktrees are not portable.
            if relative.as_posix().lower() in {".git/objects/info/alternates", ".git/commondir", ".git/gitdir"}:
                raise ValueError("Git repository depends on another directory; choose fresh Git")
            yield path, relative

def copy_code(source, stage, with_settings):
    if stage.exists():
        raise ValueError("Staging directory already exists")
    plain(stage)
    stage.mkdir()
    for path, rel in walk(source):
        if not with_settings and setting(rel):
            continue
        dest = stage / rel
        plain(dest)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, dest)
    if (source / ".git").is_dir():
        for name in ("objects", "refs", "objects/info", "objects/pack", "refs/heads", "refs/tags"):
            dest = stage / ".git" / name
            plain(dest)
            dest.mkdir(parents=True, exist_ok=True)

def copy_settings(source, stage, replace=True):
    plain(stage)
    for path, rel in walk(source, settings_only=True):
        dest = stage / rel
        plain(dest)
        if dest.exists() and not replace:
            continue
        if dest.exists() and not dest.is_file():
            raise ValueError(f"Configuration destination is not a file: {dest}")
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, dest)

def publish(stage, target, replace):
    plain(stage)
    plain(target)
    if not stage.is_dir():
        raise ValueError("Missing staging directory")
    if target.exists():
        if not replace:
            raise ValueError("Target already exists")
        if not target.is_dir():
            raise ValueError("Target is not a directory")
        # The user explicitly confirmed replacement without a retained copy.
        # Stage is fully prepared before deleting the old component.
        # Refuse linked descendants; do not follow links during deletion.
        for parent, dirs, files in os.walk(target, followlinks=False):
            for name in dirs + files:
                plain(Path(parent) / name)
        shutil.rmtree(target)
        os.rename(stage, target)
    else:
        os.rename(stage, target)

if __name__ == "__main__":
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="backslashreplace")
    try:
        mode, source, target, flag = sys.argv[1:]
        src, dst = Path(source).absolute(), Path(target).absolute()
        if mode == "copy":
            copy_code(src, dst, flag == "yes")
        elif mode == "settings":
            copy_settings(src, dst, flag == "yes")
        elif mode == "publish":
            publish(src, dst, flag == "yes")
        else:
            raise ValueError("Unknown transfer mode")
        print("SHADAR_TRANSFER_OK")
    except Exception as exc:
        print(f"Transfer error: {exc}", file=sys.stderr)
        sys.exit(1)
'@
$helper=[IO.Path]::GetTempFileName()
try{
[IO.File]::WriteAllText($helper,$payload,$utf8)
foreach($p in $plan){
Check-Cancel;$x=$p.Item
# Stage outside Forge/extensions and ComfyUI/custom_nodes. On a failure leave
# the staged files for inspection; never delete existing user data automatically.
$stageRoot=Join-Path $dst ('.shadar-transfer-'+[Guid]::NewGuid().ToString('N'))
$stage=Join-Path $stageRoot 'component'
try{
Assert-PlainPath $x.Source;Assert-PlainPath $x.Dest;Assert-PlainPath $stageRoot
[void][IO.Directory]::CreateDirectory($stageRoot)
if($p.Fresh){
Clone-Repository $git $p.Origin $stage $stageRoot
if($withSettings){Invoke-TransferHelper $envInfo.Python $dst $helper 'settings' $x.Source $stage $true}
}else{
Invoke-TransferHelper $envInfo.Python $dst $helper 'copy' $x.Source $stage ($isComfy -or $withSettings)
}
# With code-only replacement, keep the target's recognized personal settings.
if($p.Replace -and -not $withSettings -and -not $isComfy){
Invoke-TransferHelper $envInfo.Python $dst $helper 'settings' $x.Dest $stage $true
}
[void][IO.Directory]::CreateDirectory((Split-Path -Parent $x.Dest))
Invoke-TransferHelper $envInfo.Python $dst $helper 'publish' $stage $x.Dest $p.Replace
if(-not @(Get-ChildItem -LiteralPath $stageRoot -Force).Count){[IO.Directory]::Delete($stageRoot)}
Log ('Перенесён компонент: '+$x.Name);$script:ok++
$req=Join-Path $x.Dest 'requirements.txt'
if([IO.File]::Exists($req)){Assert-PlainPath $req;Install-Requirements $dst $envInfo.Python $req;Log ('Зависимости установлены: '+$x.Name);$script:ok++}
if([IO.File]::Exists((Join-Path $x.Dest 'install.py'))){
if($isComfy){Log ('Внимание: '+$x.Name+' содержит install.py. Проверьте инструкции автора; произвольные скрипты не запускаются менеджером автоматически.')}
else{Log ('install.py расширения '+$x.Name+' выполнится штатным механизмом Forge при следующем запуске.')}
}
}catch{Check-Cancel;$script:bad++;Log ('Ошибка компонента '+$x.Name+': '+$_.Exception.Message);if([IO.Directory]::Exists($stageRoot)){Log ('Папка операции: '+$stageRoot)};if($script:unsafeChange){throw}}
}
}finally{[IO.File]::Delete($helper)}
Log 'Перенос расширений / нод завершён. Настройки ядра, модели и venv не копировались.'
}

function Refresh-Maintenance([string]$preferred=''){
Refresh-BuildRegistry
$previous=if($preferred){$preferred}elseif($maintBuild.SelectedIndex -ge 0 -and $maintBuild.SelectedIndex -lt $script:maintEntries.Count){$script:maintEntries[$maintBuild.SelectedIndex].Path}else{''}
$script:maintEntries=@(Get-VisibleBuilds|Sort-Object Kind,Path)
$maintBuild.BeginUpdate();try{$maintBuild.Items.Clear();$i=0;$selected=-1;foreach($e in $script:maintEntries){[void]$maintBuild.Items.Add($e.Kind+' | '+$e.Path);if($e.Path -ieq $previous){$selected=$i};$i++};if($selected -ge 0){$maintBuild.SelectedIndex=$selected}elseif($maintBuild.Items.Count){$maintBuild.SelectedIndex=0}}finally{$maintBuild.EndUpdate()}
Refresh-MaintDetails
}
function Get-MaintEntry {
if($maintBuild.SelectedIndex -lt 0 -or $maintBuild.SelectedIndex -ge $script:maintEntries.Count){throw 'Выберите установленную сборку.'}
return $script:maintEntries[$maintBuild.SelectedIndex]
}
function Refresh-MaintDetails {
$maintEnv.Items.Clear();$script:maintEnvs=@();$maintCore.Text='Ядро: —';$maintHistory.Text='История: —';$maintActive.Text='Активное окружение: —'
if($maintBuild.SelectedIndex -lt 0 -or $maintBuild.SelectedIndex -ge $script:maintEntries.Count){return}
try{
$e=Get-MaintEntry;$r=Get-ModelRoot $e;$isComfy=$e.Kind -eq 'ComfyUI'
$head=Join-Path $r '.git\HEAD';$commit='';$branch=''
if([IO.File]::Exists($head)){$h=[IO.File]::ReadAllText($head).Trim();if($h -match '^ref: (refs/heads/.+)$'){$ref=$Matches[1];$branch=$ref.Substring(11);$p=Join-Path (Join-Path $r '.git') $ref.Replace('/','\');if([IO.File]::Exists($p)){$commit=[IO.File]::ReadAllText($p).Trim()}}else{$commit=$h}}
$maintCore.Text="Ядро: $(if($branch){$branch}else{'Git / HEAD'})  $(if($commit.Length -ge 12){$commit.Substring(0,12)}else{$commit})"
$maintHistory.Text='Точек отката: '+(@(Get-VersionHistory $r).Count)+' / 20'
$active=Get-ActiveEnvironment $r $isComfy;$script:maintEnvs=@(Get-EnvironmentCandidates $r $isComfy)
$i=0;$selected=-1;foreach($envInfo in $script:maintEnvs){$mark='';if($active -and $envInfo.Python -ieq $active.Python){$mark=' [активное]';$selected=$i};[void]$maintEnv.Items.Add($envInfo.Name+$mark+' | '+$envInfo.Path);$i++}
if($selected -ge 0){$maintEnv.SelectedIndex=$selected}elseif($maintEnv.Items.Count){$maintEnv.SelectedIndex=0}
if($active){$maintActive.Text='Активное: '+$active.Python}
}catch{Log ('Управление сборкой: '+$_.Exception.Message)}
}
function Selected-MaintEnvironment {
if($maintEnv.SelectedIndex -lt 0 -or $maintEnv.SelectedIndex -ge $script:maintEnvs.Count){throw 'Выберите окружение.'};return $script:maintEnvs[$maintEnv.SelectedIndex]
}
function Assert-ForgeMigrationLocation([string]$r){
# Migration reads JSON only. Do not validate or import unrelated launcher flags.
# Check the actual launcher text for custom settings/data paths, including quoted paths.
$bat=Get-LauncherFile $r $false
if($bat -and [IO.File]::Exists($bat)){
$text=[IO.File]::ReadAllText($bat)
if($text -match '(?i)(?<![A-Za-z0-9_-])--(?:data-dir|ui-settings-file|ui-config-file)(?=$|[\s="''])'){throw 'Обнаружен нестандартный путь данных или настроек. Миграция поддерживает стандартное расположение.'}
}
}
function Convert-MaintForgeSettings($entry){
if($entry.Kind -eq 'ComfyUI'){throw 'Миграция предназначена только для Forge.'}
$r=Get-ModelRoot $entry
$mode=Show-MaintChoice 'Миграция настроек Forge' "Целевая сборка: $r`nТолько настройки ядра Forge. Расширения не затрагиваются." @('Адаптировать текущие настройки','Перенести настройки из другого Forge','Актуализировать только ограничения интерфейса') $false 'Адаптировать текущие настройки'
if(-not $mode){return}
$active=Get-ActiveEnvironment $r $false
if(-not $active -or -not [IO.File]::Exists($active.Python)){throw 'Python выбранной сборки не найден.'}
Assert-ForgeMigrationLocation $r
$sourceArgs=@()
if($mode -eq 'Перенести настройки из другого Forge'){
$srcEntry=Choose-LinkSource $entry -Core
if(-not $srcEntry){return}
if($srcEntry.Kind -eq 'ComfyUI'){throw 'Выберите исходный Forge, а не ComfyUI.'}
$src=Get-ModelRoot $srcEntry
if($src -ieq $r){throw 'Источник и назначение — одна сборка.'}
Assert-ForgeMigrationLocation $src
$sourceArgs=@($src)
Log "Перенос настроек ядра: $src -> $r. Неизвестные параметры и сторонние расширения не копируются."
}else{Log 'Анализ выбранного Forge. Только настройки ядра. Автоматический архив не создаётся.'}
$uiArgs=@()
$uiOnly=$mode -eq 'Актуализировать только ограничения интерфейса'
if($uiOnly){$uiArgs=@('--ui-only')}
elseif(Ask "Дополнительно актуализировать minimum, maximum и step основных ползунков по коду выбранной версии Forge?`nСохранённые значения и видимость не сбрасываются. Если диапазоны менялись вручную, выберите Нет, чтобы оставить их как есть.`nДа — показать изменения в плане; Нет — обычная миграция."){$uiArgs=@('--ui-bounds')}
$source64='aW1wb3J0IGFzdAppbXBvcnQgY29weQppbXBvcnQganNvbgppbXBvcnQgb3MKaW1wb3J0IHJlCmltcG9ydCBzeXMKaW1wb3J0IHRlbXBmaWxlCmZyb20gcGF0aGxpYiBpbXBvcnQgUGF0aAoKVEFSR0VUID0gIlBSRVNFVCtUT1JDSDIxNSIKU09VUkNFID0gIlBZMzEzIgpGSUVMRFMgPSAoInNhbXBsZXIiLCAic2NoZWR1bGVyIiwgInN0ZXAiLCAiY2ZnIiwgIndpZHRoIiwgImhlaWdodCIsICJiYXRjaF9zaXplIikKTU9ERUxfRklFTERTID0geyJjaGVja3BvaW50IjogImZvcmdlX2NoZWNrcG9pbnRfIiwgIm1vZHVsZXMiOiAiZm9yZ2VfYWRkaXRpb25hbF9tb2R1bGVzXyIsCiAgICAgICAgICAgICAgICAiZHR5cGUiOiAiZm9yZ2VfdW5ldF9zdG9yYWdlX2R0eXBlXyJ9CkdMT0JBTFMgPSB7ImNoZWNrcG9pbnQiOiAic2RfbW9kZWxfY2hlY2twb2ludCIsICJtb2R1bGVzIjogImZvcmdlX2FkZGl0aW9uYWxfbW9kdWxlcyIsCiAgICAgICAgICAgImR0eXBlIjogImZvcmdlX3VuZXRfc3RvcmFnZV9kdHlwZSJ9CgpkZWYgcmVhZF9qc29uKHBhdGgsIGRlZmF1bHQ9Tm9uZSwgb3B0aW9uYWw9RmFsc2UpOgogICAgaWYgb3B0aW9uYWwgYW5kIG5vdCBwYXRoLmV4aXN0cygpOgogICAgICAgIHJldHVybiBjb3B5LmRlZXBjb3B5KGRlZmF1bHQpCiAgICBpZiBwYXRoLnN0YXQoKS5zdF9zaXplID4gMzIgKiAxMDI0ICogMTAyNDoKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKGYiSlNPTiBpcyB0b28gbGFyZ2U6IHtwYXRoLm5hbWV9IikKICAgIHJldHVybiBqc29uLmxvYWRzKHBhdGgucmVhZF90ZXh0KGVuY29kaW5nPSJ1dGYtOC1zaWciKSkKCmRlZiByZXF1aXJlX3BsYWluKHBhdGgpOgogICAgIyBSZWplY3QgY29uZmlnL3ByZXNldCBsaW5rcyBhbmQganVuY3Rpb25zOyBkbyBub3QgdG91Y2ggbW9kZWwgcGF0aHMuCiAgICBmb3IgcSBpbiAocGF0aCwgKnBhdGgucGFyZW50cyk6CiAgICAgICAgaWYgcS5pc19zeW1saW5rKCkgb3IgKHEuZXhpc3RzKCkgYW5kIGdldGF0dHIocS5sc3RhdCgpLCAic3RfZmlsZV9hdHRyaWJ1dGVzIiwgMCkgJiAweDQwMCk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoZiJMaW5rZWQgY29uZmlndXJhdGlvbiBwYXRoOiB7cX0iKQoKZGVmIGlzX251bWJlcih2KToKICAgIHJldHVybiB0eXBlKHYpIGluIChpbnQsIGZsb2F0KSBhbmQgZmxvYXQoIi1pbmYiKSA8IHYgPCBmbG9hdCgiaW5mIikKCmRlZiBjaGVja19zYW1wbGluZyh2KToKICAgIGlmIG5vdCBpc2luc3RhbmNlKHYsIGRpY3QpIG9yIG5vdCBzZXQoRklFTERTWzotMV0pLmlzc3Vic2V0KHYpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgcHJlc2V0IHNhbXBsaW5nIHNjaGVtYSIpCiAgICBpZiBzZXQodikgLSBzZXQoRklFTERTKSAtIHsiZGNmZyIsICJzaGlmdCJ9OgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVuc3VwcG9ydGVkIHByZXNldCBzYW1wbGluZyBzY2hlbWEiKQogICAgZm9yIGsgaW4gKCJzYW1wbGVyIiwgInNjaGVkdWxlciIpOgogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHZba10sIHN0cikgb3Igbm90IHZba106CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoZiJJbnZhbGlkIHtrfSIpCiAgICBmb3IgayBpbiAoInN0ZXAiLCAid2lkdGgiLCAiaGVpZ2h0IiwgImJhdGNoX3NpemUiKToKICAgICAgICBpZiBrIGluIHYgYW5kICh0eXBlKHZba10pIGlzIG5vdCBpbnQgb3IgdltrXSA8ICgxIGlmIGsgaW4gKCJzdGVwIiwgImJhdGNoX3NpemUiKSBlbHNlIDApKToKICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcihmIkludmFsaWQge2t9IikKICAgIGZvciBrIGluICgiY2ZnIiwgImRjZmciLCAic2hpZnQiKToKICAgICAgICBpZiBrIGluIHYgYW5kIChub3QgaXNfbnVtYmVyKHZba10pIG9yIHZba10gPCAwKToKICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcihmIkludmFsaWQge2t9IikKCmRlZiBjaGVja19wcmVzZXQocCk6CiAgICBpZiBub3QgaXNpbnN0YW5jZShwLCBkaWN0KSBvciBzZXQocCkgLSB7Im5hbWUiLCJhcmNoIiwidDJpIiwiaHIiLCJpMmkiLCJkaXN0aWxsIiwic2hpZnQiLCJmcHMifToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJVbnN1cHBvcnRlZCBwcmVzZXQgc2NoZW1hIikKICAgIGZvciBrIGluICgibmFtZSIsICJhcmNoIik6CiAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UocC5nZXQoayksIHN0cikgb3Igbm90IHBba10uc3RyaXAoKToKICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcihmIkludmFsaWQgcHJlc2V0IHtrfSIpCiAgICBmb3IgayBpbiAoImRpc3RpbGwiLCAic2hpZnQiKToKICAgICAgICBpZiBrIGluIHAgYW5kIHR5cGUocFtrXSkgaXMgbm90IGJvb2w6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoZiJJbnZhbGlkIHByZXNldCB7a30iKQogICAgaWYgImZwcyIgaW4gcCBhbmQgKHR5cGUocFsiZnBzIl0pIGlzIG5vdCBpbnQgb3IgcFsiZnBzIl0gPCAwKToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbnZhbGlkIGZwcyIpCiAgICBmb3IgayBpbiAoInQyaSIsImhyIiwiaTJpIik6CiAgICAgICAgY2hlY2tfc2FtcGxpbmcocC5nZXQoaykpCgpkZWYgbW9kZWxfdmFsdWVfb2soaywgdik6CiAgICBpZiBrID09ICJtb2R1bGVzIjoKICAgICAgICByZXR1cm4gaXNpbnN0YW5jZSh2LCBsaXN0KSBhbmQgYWxsKGlzaW5zdGFuY2Uocywgc3RyKSBmb3IgcyBpbiB2KQogICAgcmV0dXJuIGlzaW5zdGFuY2Uodiwgc3RyKSBvciAoayA9PSAiY2hlY2twb2ludCIgYW5kIHYgaXMgTm9uZSkKCmRlZiBjb252ZXJ0KGNvbmZpZywgYnVpbHRpbiwgZXhpc3RpbmcsIHVzZXIpOgogICAgaWYgbm90IGlzaW5zdGFuY2UoY29uZmlnLCBkaWN0KSBvciBub3QgaXNpbnN0YW5jZShleGlzdGluZywgZGljdCkgb3Igbm90IGlzaW5zdGFuY2UoYnVpbHRpbiwgbGlzdCkgb3Igbm90IGJ1aWx0aW46CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiSW52YWxpZCBjb25maWd1cmF0aW9uIG9yIHByZXNldCBKU09OIikKICAgIGlmIGNvbmZpZy5nZXQoIlZFUlNJT05fVUlEIikgIT0gU09VUkNFOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVuc3VwcG9ydGVkIG9sZCBWRVJTSU9OX1VJRDogb25seSBQWTMxMyBpcyBzdXBwb3J0ZWQiKQogICAgaWYgbm90IGlzaW5zdGFuY2UodXNlciwgbGlzdCk6CiAgICAgICAgaWYgaXNpbnN0YW5jZSh1c2VyLCBkaWN0KToKICAgICAgICAgICAgdXNlciA9IFt1c2VyXQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgdXNlci5qc29uIikKICAgIGNvbmZpZyA9IGNvcHkuZGVlcGNvcHkoY29uZmlnKQogICAgb3ZlcnJpZGVzID0gY29weS5kZWVwY29weShleGlzdGluZykKICAgIGJ5X2FyY2ggPSB7fQogICAgbmFtZXMgPSBzZXQoKQogICAgZm9yIHAgaW4gYnVpbHRpbjoKICAgICAgICBjaGVja19wcmVzZXQocCkKICAgICAgICBpZiBwWyJhcmNoIl0gaW4gYnlfYXJjaCBvciBwWyJuYW1lIl0gaW4gbmFtZXM6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkR1cGxpY2F0ZSBidWlsdGluIGFyY2gvbmFtZSIpCiAgICAgICAgYnlfYXJjaFtwWyJhcmNoIl1dID0gcAogICAgICAgIG5hbWVzLmFkZChwWyJuYW1lIl0pCiAgICBmb3IgYXJjaCwgcCBpbiBvdmVycmlkZXMuaXRlbXMoKToKICAgICAgICBjaGVja19wcmVzZXQocCkKICAgICAgICBpZiBhcmNoIG5vdCBpbiBieV9hcmNoIG9yIHBbImFyY2giXSAhPSBhcmNoOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJVbmtub3duIG9yIG1pc21hdGNoZWQgb3ZlcnJpZGUgYXJjaGl0ZWN0dXJlIikKICAgIGVmZmVjdGl2ZSA9IHthOiBvdmVycmlkZXMuZ2V0KGEsIHApIGZvciBhLCBwIGluIGJ5X2FyY2guaXRlbXMoKX0KICAgIG5hbWVzID0ge3BbIm5hbWUiXSBmb3IgcCBpbiBlZmZlY3RpdmUudmFsdWVzKCl9CiAgICBpZiBsZW4obmFtZXMpICE9IGxlbihlZmZlY3RpdmUpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkR1cGxpY2F0ZSBlZmZlY3RpdmUgcHJlc2V0IG5hbWUiKQogICAgZm9yIHAgaW4gdXNlcjoKICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShwLCBkaWN0KSBvciBub3QgaXNpbnN0YW5jZShwLmdldCgibmFtZSIpLCBzdHIpOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbnZhbGlkIHVzZXIgcHJlc2V0IikKICAgICAgICBuYW1lcy5hZGQocFsibmFtZSJdKQogICAgb2xkX2FjdGl2ZSA9IGNvbmZpZy5nZXQoImZvcmdlX3ByZXNldCIpCiAgICByZWNvcmRzID0gY29uZmlnLmdldCgiZm9yZ2VfcHJlc2V0X21vZGVscyIsIHt9KQogICAgaWYgbm90IGlzaW5zdGFuY2UocmVjb3JkcywgZGljdCkgb3IgYW55KG5vdCBpc2luc3RhbmNlKHYsIGRpY3QpIGZvciB2IGluIHJlY29yZHMudmFsdWVzKCkpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgZm9yZ2VfcHJlc2V0X21vZGVscyIpCiAgICBjaGFuZ2VkID0gMAogICAga2VwdCA9IDAKICAgIHVuc3VwcG9ydGVkID0gc2V0KCkKICAgIGZvciBrIGluIGNvbmZpZzoKICAgICAgICBtID0gcmUuZnVsbG1hdGNoKHIiKC4rPylfKD86dDJpfGkyaSlfKD86c2FtcGxlcnxzY2hlZHVsZXJ8c3RlcHxjZmd8ZGNmZ3xzaGlmdHx3aWR0aHxoZWlnaHR8YmF0Y2hfc2l6ZXxocl9zdGVwfGhyX2NmZ3xocl9kY2ZnKSIsIGspCiAgICAgICAgaWYgbSBhbmQgbVsxXSBub3QgaW4gYnlfYXJjaDoKICAgICAgICAgICAgdW5zdXBwb3J0ZWQuYWRkKG1bMV0pCiAgICBmb3IgYXJjaCwgb3JpZ2luYWwgaW4gYnlfYXJjaC5pdGVtcygpOgogICAgICAgIHByZXNldCA9IGNvcHkuZGVlcGNvcHkoZWZmZWN0aXZlW2FyY2hdKQogICAgICAgIGhhdmVfb2xkID0gRmFsc2UKICAgICAgICBpZiBhcmNoIGluIG92ZXJyaWRlczoKICAgICAgICAgICAga2VwdCArPSAxCiAgICAgICAgZWxzZToKICAgICAgICAgICAgc2hvdyA9IGFyY2ggKyAiX3Nob3dfc2hpZnQiCiAgICAgICAgICAgIGlmIHNob3cgaW4gY29uZmlnIGFuZCBub3QgcHJlc2V0LmdldCgiZGlzdGlsbCIsIEZhbHNlKToKICAgICAgICAgICAgICAgIGlmIHR5cGUoY29uZmlnW3Nob3ddKSBpcyBub3QgYm9vbDoKICAgICAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKGYiSW52YWxpZCB7c2hvd30iKQogICAgICAgICAgICAgICAgcHJlc2V0WyJzaGlmdCJdID0gY29uZmlnW3Nob3ddCiAgICAgICAgICAgICAgICBoYXZlX29sZCA9IFRydWUKICAgICAgICAgICAgZm9yIG1vZGUsIHByZWZpeCBpbiAoKCJ0MmkiLCJ0MmkiKSwoImhyIiwidDJpX2hyIiksKCJpMmkiLCJpMmkiKSk6CiAgICAgICAgICAgICAgICBmb3IgZmllbGQgaW4gRklFTERTICsgKCJkY2ZnIiwgInNoaWZ0Iik6CiAgICAgICAgICAgICAgICAgICAga2V5ID0gZiJ7YXJjaH1fe3ByZWZpeH1fe2ZpZWxkfSIKICAgICAgICAgICAgICAgICAgICBpZiBrZXkgbm90IGluIGNvbmZpZzoKICAgICAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgICAgICBkZXN0ID0gZmllbGQKICAgICAgICAgICAgICAgICAgICBpZiBmaWVsZCA9PSAiZGNmZyIgYW5kIG5vdCBwcmVzZXQuZ2V0KCJkaXN0aWxsIiwgRmFsc2UpOgogICAgICAgICAgICAgICAgICAgICAgICBkZXN0ID0gInNoaWZ0IgogICAgICAgICAgICAgICAgICAgICAgICAjIElmIGFuIGV4cGxpY2l0IG9sZCBzaGlmdCBleGlzdHMsIGl0IHdpbnMuCiAgICAgICAgICAgICAgICAgICAgICAgIGlmIGYie2FyY2h9X3twcmVmaXh9X3NoaWZ0IiBpbiBjb25maWc6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgICAgIHByZXNldFttb2RlXVtkZXN0XSA9IGNvbmZpZ1trZXldCiAgICAgICAgICAgICAgICAgICAgaGF2ZV9vbGQgPSBUcnVlCiAgICAgICAgICAgIGlmIGhhdmVfb2xkOgogICAgICAgICAgICAgICAgY2hlY2tfcHJlc2V0KHByZXNldCkKICAgICAgICAgICAgICAgIG92ZXJyaWRlc1thcmNoXSA9IHByZXNldAogICAgICAgICAgICAgICAgY2hhbmdlZCArPSAxCiAgICAgICAgcmVjID0ge30KICAgICAgICBmb3IgZGVzdCwgcHJlZml4IGluIE1PREVMX0ZJRUxEUy5pdGVtcygpOgogICAgICAgICAgICBrZXkgPSBwcmVmaXggKyBhcmNoCiAgICAgICAgICAgIGlmIGtleSBpbiBjb25maWc6CiAgICAgICAgICAgICAgICByZWNbZGVzdF0gPSBjb25maWdba2V5XQogICAgICAgIGlmIGFyY2ggPT0gb2xkX2FjdGl2ZToKICAgICAgICAgICAgZm9yIGRlc3QsIGtleSBpbiBHTE9CQUxTLml0ZW1zKCk6CiAgICAgICAgICAgICAgICBpZiBrZXkgaW4gY29uZmlnOgogICAgICAgICAgICAgICAgICAgIHJlY1tkZXN0XSA9IGNvbmZpZ1trZXldCiAgICAgICAgaWYgcmVjOgogICAgICAgICAgICBmb3IgaywgdiBpbiByZWMuaXRlbXMoKToKICAgICAgICAgICAgICAgIGlmIG5vdCBtb2RlbF92YWx1ZV9vayhrLCB2KToKICAgICAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKGYiSW52YWxpZCBtb2RlbCBzZWxlY3Rpb246IHthcmNofS97a30iKQogICAgICAgICAgICAjIEEgcHJldmlvdXNseSBtaWdyYXRlZCBvciBlZGl0ZWQgcmVjb3JkIHRha2VzIHByaW9yaXR5LgogICAgICAgICAgICByZWNvcmRzW3ByZXNldFsibmFtZSJdXSA9IHsqKnJlYywgKipyZWNvcmRzLmdldChwcmVzZXRbIm5hbWUiXSwge30pfQogICAgaWYgb2xkX2FjdGl2ZSBpbiBlZmZlY3RpdmU6CiAgICAgICAgc2VsZWN0ZWQgPSBlZmZlY3RpdmVbb2xkX2FjdGl2ZV1bIm5hbWUiXQogICAgZWxpZiBpc2luc3RhbmNlKG9sZF9hY3RpdmUsIHN0cikgYW5kIG9sZF9hY3RpdmUgaW4gbmFtZXM6CiAgICAgICAgc2VsZWN0ZWQgPSBvbGRfYWN0aXZlCiAgICBlbHNlOgogICAgICAgIHNlbGVjdGVkID0gbmV4dChpdGVyKGVmZmVjdGl2ZS52YWx1ZXMoKSkpWyJuYW1lIl0KICAgICAgICBwcmludCgiUHJldmlvdXMgcHJlc2V0IHVuYXZhaWxhYmxlOyBzZWxlY3RlZDoiLCBzZWxlY3RlZCkKICAgIGNvbmZpZ1siZm9yZ2VfcHJlc2V0Il0gPSBzZWxlY3RlZAogICAgY29uZmlnWyJmb3JnZV9wcmVzZXRfbW9kZWxzIl0gPSByZWNvcmRzCiAgICBjb25maWdbIlZFUlNJT05fVUlEIl0gPSBUQVJHRVQKICAgIHJldHVybiBjb25maWcsIG92ZXJyaWRlcywgY2hhbmdlZCwga2VwdCwgc29ydGVkKHVuc3VwcG9ydGVkKQoKZGVmIHNlcmlhbGl6ZShkYXRhKToKICAgIHJldHVybiAoanNvbi5kdW1wcyhkYXRhLCBlbnN1cmVfYXNjaWk9RmFsc2UsIGluZGVudD00LCBhbGxvd19uYW49RmFsc2UpICsgIlxuIikuZW5jb2RlKCJ1dGYtOCIpCgpQQVRIX0tFWVMgPSB7CiAgICAidGVtcF9kaXIiLCAib3V0ZGlyX3NhbXBsZXMiLCAib3V0ZGlyX2dyaWRzIiwgIm91dGRpcl90eHQyaW1nX3NhbXBsZXMiLAogICAgIm91dGRpcl9oaXJlc19zYW1wbGVzIiwgIm91dGRpcl9pbWcyaW1nX3NhbXBsZXMiLCAib3V0ZGlyX2V4dHJhc19zYW1wbGVzIiwKICAgICJvdXRkaXJfdmlkZW9zIiwgIm91dGRpcl90eHQyaW1nX2dyaWRzIiwgIm91dGRpcl9pbWcyaW1nX2dyaWRzIiwKICAgICJvdXRkaXJfc2F2ZSIsICJvdXRkaXJfaW5pdF9pbWFnZXMiLAp9CgpkZWYgcmVhZF9zb3VyY2UocGF0aCk6CiAgICByZXF1aXJlX3BsYWluKHBhdGgpCiAgICBpZiBwYXRoLnN0YXQoKS5zdF9zaXplID4gOCAqIDEwMjQgKiAxMDI0OgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoZiJTb3VyY2UgdG9vIGxhcmdlOiB7cGF0aC5uYW1lfSIpCiAgICByZXR1cm4gYXN0LnBhcnNlKHBhdGgucmVhZF90ZXh0KGVuY29kaW5nPSJ1dGYtOC1zaWciKSwgZmlsZW5hbWU9c3RyKHBhdGgpKQoKZGVmIGdldF91aWQodHJlZSk6CiAgICBmb3Igbm9kZSBpbiB0cmVlLmJvZHk6CiAgICAgICAgaWYgaXNpbnN0YW5jZShub2RlLCBhc3QuQXNzaWduKToKICAgICAgICAgICAgbmFtZXMgPSBub2RlLnRhcmdldHMKICAgICAgICBlbGlmIGlzaW5zdGFuY2Uobm9kZSwgYXN0LkFubkFzc2lnbik6CiAgICAgICAgICAgIG5hbWVzID0gW25vZGUudGFyZ2V0XQogICAgICAgIGVsc2U6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYgYW55KGlzaW5zdGFuY2UobiwgYXN0Lk5hbWUpIGFuZCBuLmlkID09ICJWRVJTSU9OX1VJRCIgZm9yIG4gaW4gbmFtZXMpOgogICAgICAgICAgICBpZiBpc2luc3RhbmNlKG5vZGUudmFsdWUsIGFzdC5Db25zdGFudCkgYW5kIGlzaW5zdGFuY2Uobm9kZS52YWx1ZS52YWx1ZSwgc3RyKToKICAgICAgICAgICAgICAgIHJldHVybiBub2RlLnZhbHVlLnZhbHVlCiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVucmVjb2duaXplZCB0YXJnZXQgVkVSU0lPTl9VSUQiKQogICAgcmV0dXJuIE5vbmUKCmRlZiBsaXRlcmFsKG5vZGUpOgogICAgdHJ5OgogICAgICAgIHJldHVybiBUcnVlLCBhc3QubGl0ZXJhbF9ldmFsKG5vZGUpCiAgICBleGNlcHQgKFZhbHVlRXJyb3IsIFR5cGVFcnJvciwgU3ludGF4RXJyb3IpOgogICAgICAgIHJldHVybiBGYWxzZSwgTm9uZQoKZGVmIG9wdGlvbl9zcGVjcyhyb290KToKICAgIHNwZWNzID0ge30KICAgIHByaW1hcnkgPSByb290IC8gIm1vZHVsZXMiIC8gInNoYXJlZF9vcHRpb25zLnB5IgogICAgaWYgbm90IHByaW1hcnkuaXNfZmlsZSgpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlRhcmdldCBjb3JlIHNldHRpbmdzIHNvdXJjZSBub3QgZm91bmQ7IG5vIGNoYW5nZXMgbWFkZSIpCiAgICBmb3IgcGF0aCBpbiAocHJpbWFyeSwgcm9vdCAvICJtb2R1bGVzX2ZvcmdlIiAvICJzaGFyZWRfb3B0aW9ucy5weSIpOgogICAgICAgIGlmIG5vdCBwYXRoLmlzX2ZpbGUoKToKICAgICAgICAgICAgY29udGludWUKICAgICAgICBmb3Igbm9kZSBpbiBhc3Qud2FsayhyZWFkX3NvdXJjZShwYXRoKSk6CiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKG5vZGUsIGFzdC5EaWN0KToKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIGZvciBrZXksIHZhbHVlIGluIHppcChub2RlLmtleXMsIG5vZGUudmFsdWVzKToKICAgICAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGtleSwgYXN0LkNvbnN0YW50KSBvciBub3QgaXNpbnN0YW5jZShrZXkudmFsdWUsIHN0cik6CiAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgIGNhbGwgPSB2YWx1ZQogICAgICAgICAgICAgICAgd2hpbGUgaXNpbnN0YW5jZShjYWxsLCBhc3QuQ2FsbCkgYW5kIGlzaW5zdGFuY2UoY2FsbC5mdW5jLCBhc3QuQXR0cmlidXRlKToKICAgICAgICAgICAgICAgICAgICBjYWxsID0gY2FsbC5mdW5jLnZhbHVlCiAgICAgICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShjYWxsLCBhc3QuQ2FsbCkgb3Igbm90IGlzaW5zdGFuY2UoY2FsbC5mdW5jLCBhc3QuTmFtZSkgb3IgY2FsbC5mdW5jLmlkICE9ICJPcHRpb25JbmZvIiBvciBub3QgY2FsbC5hcmdzOgogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICBrbm93biwgZGVmYXVsdCA9IGxpdGVyYWwoY2FsbC5hcmdzWzBdKQogICAgICAgICAgICAgICAgY2hvaWNlcyA9IE5vbmUKICAgICAgICAgICAgICAgIGZvciBhcmcgaW4gWypjYWxsLmFyZ3NbMTpdLCAqKGt3LnZhbHVlIGZvciBrdyBpbiBjYWxsLmtleXdvcmRzKV06CiAgICAgICAgICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShhcmcsIGFzdC5EaWN0KToKICAgICAgICAgICAgICAgICAgICAgICAgZm9yIGssIHYgaW4gemlwKGFyZy5rZXlzLCBhcmcudmFsdWVzKToKICAgICAgICAgICAgICAgICAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoaywgYXN0LkNvbnN0YW50KSBhbmQgay52YWx1ZSA9PSAiY2hvaWNlcyI6CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgb2ssIHZhbHVlcyA9IGxpdGVyYWwodikKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBpZiBvayBhbmQgaXNpbnN0YW5jZSh2YWx1ZXMsICh0dXBsZSwgbGlzdCkpOgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjaG9pY2VzID0gdmFsdWVzCiAgICAgICAgICAgICAgICBzcGVjc1trZXkudmFsdWVdID0gKGtub3duLCBkZWZhdWx0LCBjaG9pY2VzKQogICAgaWYgbm90IHNwZWNzOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIk5vIGNvcmUgT3B0aW9uSW5mbyBkZWZpbml0aW9ucyBmb3VuZDsgbm8gY2hhbmdlcyBtYWRlIikKICAgIHJldHVybiBzcGVjcwoKZGVmIHRhcmdldF9vdXRwdXRfZGlyKHJvb3QpOgogICAgcGF0aCA9IHJvb3QgLyAibW9kdWxlcyIgLyAicGF0aHNfaW50ZXJuYWwucHkiCiAgICBpZiBub3QgcGF0aC5pc19maWxlKCk6CiAgICAgICAgcmV0dXJuIE5vbmUKICAgIGZvciBub2RlIGluIHJlYWRfc291cmNlKHBhdGgpLmJvZHk6CiAgICAgICAgaWYgaXNpbnN0YW5jZShub2RlLCBhc3QuQXNzaWduKSBhbmQgYW55KGlzaW5zdGFuY2UobiwgYXN0Lk5hbWUpIGFuZCBuLmlkID09ICJkZWZhdWx0X291dHB1dF9kaXIiIGZvciBuIGluIG5vZGUudGFyZ2V0cyk6CiAgICAgICAgICAgIHZhbCA9IG5vZGUudmFsdWUKICAgICAgICAgICAgaWYgKGlzaW5zdGFuY2UodmFsLCBhc3QuQ2FsbCkgYW5kIGxlbih2YWwuYXJncykgPT0gMgogICAgICAgICAgICAgICAgYW5kIGlzaW5zdGFuY2UodmFsLmFyZ3NbMF0sIGFzdC5OYW1lKSBhbmQgdmFsLmFyZ3NbMF0uaWQgPT0gImRhdGFfcGF0aCIKICAgICAgICAgICAgICAgIGFuZCBpc2luc3RhbmNlKHZhbC5hcmdzWzFdLCBhc3QuQ29uc3RhbnQpIGFuZCB2YWwuYXJnc1sxXS52YWx1ZSBpbiAoIm91dHB1dCIsICJvdXRwdXRzIikpOgogICAgICAgICAgICAgICAgcmV0dXJuIHZhbC5hcmdzWzFdLnZhbHVlCiAgICByZXR1cm4gTm9uZQoKZGVmIGFkYXB0X29wdGlvbnMoY2ZnLCBzcGVjcyk6CiAgICBjaGFuZ2VzLCB3YXJuaW5ncyA9IFtdLCBbXQogICAga2V5ID0gInF1aWNrc2V0dGluZ3NfYWNjb3JkaW9uIgogICAgaWYga2V5IGluIGNmZyBhbmQga2V5IGluIHNwZWNzOgogICAgICAgIGtub3duLCBkZWZhdWx0LCBjaG9pY2VzID0gc3BlY3Nba2V5XQogICAgICAgIG9sZCA9IGNmZ1trZXldCiAgICAgICAgbmV3ID0gb2xkCiAgICAgICAgaWYga25vd24gYW5kIHR5cGUoZGVmYXVsdCkgaXMgc3RyIGFuZCBjaG9pY2VzIGFuZCBzZXQoY2hvaWNlcykgPT0geyJPZmYiLCAiQ2xvc2VkIiwgIk9wZW5lZCJ9IGFuZCB0eXBlKG9sZCkgaXMgYm9vbDoKICAgICAgICAgICAgbmV3ID0gIkNsb3NlZCIgaWYgb2xkIGVsc2UgIk9mZiIKICAgICAgICBlbGlmIGtub3duIGFuZCB0eXBlKGRlZmF1bHQpIGlzIGJvb2wgYW5kIHR5cGUob2xkKSBpcyBzdHIgYW5kIG9sZCBpbiAoIk9mZiIsICJDbG9zZWQiLCAiT3BlbmVkIik6CiAgICAgICAgICAgIG5ldyA9IG9sZCAhPSAiT2ZmIgogICAgICAgIGlmIHR5cGUobmV3KSBpcyBub3QgdHlwZShvbGQpIG9yIG5ldyAhPSBvbGQ6CiAgICAgICAgICAgIGNmZ1trZXldID0gbmV3CiAgICAgICAgICAgIGNoYW5nZXMuYXBwZW5kKGYie2tleX06IHtvbGQhcn0gLT4ge25ldyFyfSIpCiAgICBmb3Iga2V5LCAoa25vd24sIGRlZmF1bHQsIGNob2ljZXMpIGluIHNvcnRlZChzcGVjcy5pdGVtcygpKToKICAgICAgICBpZiBrZXkgbm90IGluIGNmZzoKICAgICAgICAgICAgY29udGludWUKICAgICAgICB2ID0gY2ZnW2tleV0KICAgICAgICBpZiBrbm93biBhbmQgZGVmYXVsdCBpcyBub3QgTm9uZSBhbmQgdHlwZShkZWZhdWx0KSBpbiAoc3RyLCBib29sLCBpbnQsIGZsb2F0LCBsaXN0LCBkaWN0KToKICAgICAgICAgICAgZXhwZWN0ZWQgPSB0eXBlKGRlZmF1bHQpCiAgICAgICAgICAgIHZhbGlkID0gdHlwZSh2KSBpcyBleHBlY3RlZCBvciAoZXhwZWN0ZWQgaW4gKGZsb2F0LCBpbnQpIGFuZCB0eXBlKHYpIGluIChmbG9hdCwgaW50KSkKICAgICAgICAgICAgaWYgbm90IHZhbGlkOgogICAgICAgICAgICAgICAgd2FybmluZ3MuYXBwZW5kKGYiUmV2aWV3IGNvcmUgb3B0aW9uIHtrZXl9OiB7dHlwZSh2KS5fX25hbWVfX30gIT0ge2V4cGVjdGVkLl9fbmFtZV9ffTsga2VwdCB1bmNoYW5nZWQiKQogICAgICAgIGlmIGNob2ljZXMgYW5kIGlzaW5zdGFuY2UodiwgKHN0ciwgaW50LCBmbG9hdCwgYm9vbCkpIGFuZCB2IG5vdCBpbiBjaG9pY2VzOgogICAgICAgICAgICB3YXJuaW5ncy5hcHBlbmQoZiJSZXZpZXcgY29yZSBvcHRpb24ge2tleX06IHZhbHVlIG5vdCBhbW9uZyB0YXJnZXQgY2hvaWNlczsga2VwdCB1bmNoYW5nZWQiKQogICAgcmV0dXJuIGNoYW5nZXMsIHdhcm5pbmdzCgpkZWYgaXNfaW5zaWRlKHJvb3QsIHBhdGgpOgogICAgdHJ5OgogICAgICAgIHJldHVybiBvcy5wYXRoLmNvbW1vbnBhdGgoW29zLnBhdGgubm9ybWNhc2Uoc3RyKHJvb3QpKSwgb3MucGF0aC5ub3JtY2FzZShzdHIocGF0aCkpXSkgPT0gb3MucGF0aC5ub3JtY2FzZShzdHIocm9vdCkpCiAgICBleGNlcHQgVmFsdWVFcnJvcjoKICAgICAgICByZXR1cm4gRmFsc2UKCmRlZiBwYXRoX3BsYW4ocm9vdCwgY2ZnLCBzcGVjcywgb3V0cHV0X25hbWUpOgogICAgZGlycywgd2FybmluZ3MsIGNoYW5nZXMgPSBzZXQoKSwgW10sIFtdCiAgICBmb3Iga2V5IGluIHNvcnRlZChQQVRIX0tFWVMgJiBzcGVjcy5rZXlzKCkpOgogICAgICAgIGlmIGtleSBub3QgaW4gY2ZnOgogICAgICAgICAgICBpZiBrZXkgPT0gInRlbXBfZGlyIjoKICAgICAgICAgICAgICAgIGtub3duLCBkZWZhdWx0LCBfID0gc3BlY3Nba2V5XQogICAgICAgICAgICAgICAgaWYgbm90IGtub3duIGFuZCBub3QgKHJvb3QgLyAidG1wIikuaXNfZGlyKCk6CiAgICAgICAgICAgICAgICAgICAgZGlycy5hZGQocm9vdCAvICJ0bXAiKQogICAgICAgICAgICBjb250aW51ZQogICAgICAgIHYgPSBjZmdba2V5XQogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHYsIHN0cikgb3Igbm90IHY6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgcCA9IFBhdGgodikKICAgICAgICBpZiBwLmRyaXZlIGFuZCBub3QgcC5pc19hYnNvbHV0ZSgpIG9yIChvcy5uYW1lID09ICJudCIgYW5kIHAuYW5jaG9yIGFuZCBub3QgcC5pc19hYnNvbHV0ZSgpKToKICAgICAgICAgICAgd2FybmluZ3MuYXBwZW5kKGYiUmV2aWV3IGRyaXZlLXJlbGF0aXZlIG9yIHJvb3RlZCBwYXRoIHtrZXl9OyBsZWZ0IHVuY2hhbmdlZCIpCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgcGF0aCA9IFBhdGgob3MucGF0aC5hYnNwYXRoKHAgaWYgcC5pc19hYnNvbHV0ZSgpIGVsc2Ugcm9vdCAvIHApKQogICAgICAgIGlmIHBhdGguaXNfZGlyKCk6CiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYgbm90IGlzX2luc2lkZShyb290LCBwYXRoKToKICAgICAgICAgICAgY2FuZGlkYXRlcyA9IFsoUGF0aCgidG1wIiksIGtleSA9PSAidGVtcF9kaXIiKV0KICAgICAgICAgICAgaWYgb3V0cHV0X25hbWUgYW5kIGtleS5zdGFydHN3aXRoKCJvdXRkaXJfIik6CiAgICAgICAgICAgICAgICBmb3IgdG9wIGluICgib3V0cHV0IiwgIm91dHB1dHMiKToKICAgICAgICAgICAgICAgICAgICB0YWlsID0gUGF0aCh0b3ApCiAgICAgICAgICAgICAgICAgICAgaWYgcGF0aC5uYW1lIGFuZCBwYXRoLnBhcmVudC5uYW1lLmxvd2VyKCkgPT0gdG9wOgogICAgICAgICAgICAgICAgICAgICAgICB0YWlsID0gdGFpbCAvIHBhdGgubmFtZQogICAgICAgICAgICAgICAgICAgIGNhbmRpZGF0ZXMuYXBwZW5kKCh0YWlsLCBUcnVlKSkKICAgICAgICAgICAgcmViYXNlZCA9IE5vbmUKICAgICAgICAgICAgZm9yIHN1ZmZpeCwgYWxsb3dlZCBpbiBjYW5kaWRhdGVzOgogICAgICAgICAgICAgICAgaWYgbm90IGFsbG93ZWQgb3IgbGVuKHBhdGgucGFydHMpIDw9IGxlbihzdWZmaXgucGFydHMpOgogICAgICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgICAgICBpZiB0dXBsZSh4Lmxvd2VyKCkgZm9yIHggaW4gcGF0aC5wYXJ0c1stbGVuKHN1ZmZpeC5wYXJ0cyk6XSkgIT0gdHVwbGUoeC5sb3dlcigpIGZvciB4IGluIHN1ZmZpeC5wYXJ0cyk6CiAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgICAgIG90aGVyID0gcGF0aAogICAgICAgICAgICAgICAgZm9yIF8gaW4gc3VmZml4LnBhcnRzOgogICAgICAgICAgICAgICAgICAgIG90aGVyID0gb3RoZXIucGFyZW50CiAgICAgICAgICAgICAgICBpZiBvdGhlciAhPSByb290IGFuZCAob3RoZXIgLyAibGF1bmNoLnB5IikuaXNfZmlsZSgpIGFuZCAob3RoZXIgLyAibW9kdWxlcyIgLyAic2hhcmVkX29wdGlvbnMucHkiKS5pc19maWxlKCk6CiAgICAgICAgICAgICAgICAgICAgcmVsYXRpdmUgPSBQYXRoKCJ0bXAiKSBpZiBrZXkgPT0gInRlbXBfZGlyIiBlbHNlIFBhdGgob3V0cHV0X25hbWUsICpzdWZmaXgucGFydHNbMTpdKQogICAgICAgICAgICAgICAgICAgIHJlYmFzZWQgPSByb290IC8gcmVsYXRpdmUKICAgICAgICAgICAgICAgICAgICBicmVhawogICAgICAgICAgICBpZiByZWJhc2VkIGlzIE5vbmU6CiAgICAgICAgICAgICAgICB3YXJuaW5ncy5hcHBlbmQoZiJNaXNzaW5nIGV4dGVybmFsIGRpcmVjdG9yeSBmb3Ige2tleX07IGtlcHQgdW5jaGFuZ2VkIikKICAgICAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgICAgIHBhdGggPSByZWJhc2VkCiAgICAgICAgICAgIGNmZ1trZXldID0gc3RyKHBhdGgucmVsYXRpdmVfdG8ocm9vdCkpCiAgICAgICAgICAgIGNoYW5nZXMuYXBwZW5kKGYie2tleX06IHJlYmFzZWQgbWlzc2luZyBzdGFuZGFyZCBGb3JnZSBkaXJlY3RvcnkgdG8ge2NmZ1trZXldfSIpCiAgICAgICAgaWYgcGF0aC5leGlzdHMoKSBhbmQgbm90IHBhdGguaXNfZGlyKCk6CiAgICAgICAgICAgIHdhcm5pbmdzLmFwcGVuZChmIlBhdGggZm9yIHtrZXl9IGlzIGEgZmlsZTsga2VwdCB1bmNoYW5nZWQiKQogICAgICAgICAgICBjb250aW51ZQogICAgICAgIHJlcXVpcmVfcGxhaW4ocGF0aCkKICAgICAgICBpZiBub3QgcGF0aC5pc19kaXIoKToKICAgICAgICAgICAgZGlycy5hZGQocGF0aCkKICAgIGlmIG91dHB1dF9uYW1lOgogICAgICAgIGRlZmF1bHQgPSByb290IC8gb3V0cHV0X25hbWUKICAgICAgICBpZiBub3QgZGVmYXVsdC5pc19kaXIoKToKICAgICAgICAgICAgcmVxdWlyZV9wbGFpbihkZWZhdWx0KQogICAgICAgICAgICBkaXJzLmFkZChkZWZhdWx0KQogICAgZm9yIHBhdGggaW4gZGlyczoKICAgICAgICBpZiBwYXRoLmV4aXN0cygpIGFuZCBub3QgcGF0aC5pc19kaXIoKToKICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcihmIkRpcmVjdG9yeSBibG9ja2VkIGJ5IGEgZmlsZToge3BhdGh9IikKICAgIHJldHVybiBzb3J0ZWQoZGlycywga2V5PXN0ciksIGNoYW5nZXMsIHdhcm5pbmdzCgoKZGVmIHJldmVyc2VfcHJlc2V0cyhjZmcsIHRhcmdldF9yb290LCBwcmVzZXRfcm9vdCk6CiAgICAiIiJLbm93biBkb3duZ3JhZGUgUFJFU0VUK1RPUkNIMjE1IC0+IFBZMzEzOyBuZXZlciBleGVjdXRlIEZvcmdlIGNvZGUuIiIiCiAgICBhcmNoZXMgPSBvbGRfYXJjaGVzKHRhcmdldF9yb290KQogICAgaWYgbm90IGFyY2hlczoKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJPbGQgRm9yZ2UgUHJlc2V0QXJjaCBub3QgZm91bmQ7IGRvd25ncmFkZSBzdG9wcGVkIHdpdGhvdXQgY2hhbmdlcyIpCiAgICByZXN1bHQgPSBjb3B5LmRlZXBjb3B5KGNmZykKICAgIG1lc3NhZ2VzLCB3YXJuaW5ncyA9IFtdLCBbXQogICAgZGlyZWN0b3J5ID0gcHJlc2V0X3Jvb3QgLyAicHJlc2V0cyIKICAgIGJ1aWx0aW4gPSBzYWZlX2pzb24oZGlyZWN0b3J5IC8gImJ1aWx0aW4uanNvbiIsIFtdLCBUcnVlKQogICAgb3ZlcnJpZGVzID0gb2JqZWN0X2pzb24oZGlyZWN0b3J5IC8gIm92ZXJyaWRlcy5qc29uIiwge30sIFRydWUpCiAgICB1c2VycyA9IHNhZmVfanNvbihkaXJlY3RvcnkgLyAidXNlci5qc29uIiwgW10sIFRydWUpCiAgICBpZiBpc2luc3RhbmNlKHVzZXJzLCBkaWN0KToKICAgICAgICB1c2VycyA9IFt1c2Vyc10KICAgIGlmIG5vdCBpc2luc3RhbmNlKGJ1aWx0aW4sIGxpc3QpIG9yIG5vdCBpc2luc3RhbmNlKHVzZXJzLCBsaXN0KToKICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbnZhbGlkIG5ldyBwcmVzZXQgSlNPTiIpCiAgICBlZmZlY3RpdmUgPSB7fQogICAgZm9yIHAgaW4gYnVpbHRpbjoKICAgICAgICBjaGVja19wcmVzZXQocCkKICAgICAgICBpZiBwWyJhcmNoIl0gaW4gZWZmZWN0aXZlOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJEdXBsaWNhdGUgYnVpbHRpbiBhcmNoaXRlY3R1cmUiKQogICAgICAgIGVmZmVjdGl2ZVtwWyJhcmNoIl1dID0gcAogICAgZm9yIGFyY2gsIHAgaW4gb3ZlcnJpZGVzLml0ZW1zKCk6CiAgICAgICAgY2hlY2tfcHJlc2V0KHApCiAgICAgICAgaWYgYXJjaCAhPSBwWyJhcmNoIl06CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIk1pc21hdGNoZWQgcHJlc2V0IG92ZXJyaWRlIikKICAgICAgICBlZmZlY3RpdmVbYXJjaF0gPSBwCiAgICBhY3RpdmUgPSBjZmcuZ2V0KCJmb3JnZV9wcmVzZXQiKQogICAgYWN0aXZlID0gYWN0aXZlIGlmIGlzaW5zdGFuY2UoYWN0aXZlLCBzdHIpIGVsc2UgIiIKICAgIGFjdGl2ZV9hcmNoID0gYWN0aXZlLmxvd2VyKCkgaWYgYWN0aXZlLmxvd2VyKCkgaW4gYXJjaGVzIGVsc2UgTm9uZQogICAgYWN0aXZlX3ByZXNldCA9IE5vbmUKICAgIGZvciBwIGluIFsqZWZmZWN0aXZlLnZhbHVlcygpLCAqdXNlcnNdOgogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHAsIGRpY3QpOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbnZhbGlkIHVzZXIgcHJlc2V0IikKICAgICAgICBpZiBwLmdldCgibmFtZSIpID09IGFjdGl2ZToKICAgICAgICAgICAgY2hlY2tfcHJlc2V0KHApCiAgICAgICAgICAgIGlmIHBbImFyY2giXSBpbiBhcmNoZXM6CiAgICAgICAgICAgICAgICBhY3RpdmVfYXJjaCA9IHBbImFyY2giXQogICAgICAgICAgICAgICAgYWN0aXZlX3ByZXNldCA9IHAKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIHdhcm5pbmdzLmFwcGVuZCgiQWN0aXZlIG5ldyBwcmVzZXQgYXJjaGl0ZWN0dXJlIHVuYXZhaWxhYmxlIGluIG9sZCBGb3JnZSIpCiAgICBpZiB1c2VyczoKICAgICAgICB3YXJuaW5ncy5hcHBlbmQoIkN1c3RvbSBwcmVzZXRzIGNhbm5vdCBhbGwgYmUgcmVwcmVzZW50ZWQgYnkgb2xkIEZvcmdlOyBvcmlnaW5hbCBKU09OIGZpbGVzIGtlcHQiKQogICAgcmVjb3JkcyA9IGNmZy5nZXQoImZvcmdlX3ByZXNldF9tb2RlbHMiLCB7fSkKICAgIGlmIG5vdCBpc2luc3RhbmNlKHJlY29yZHMsIGRpY3QpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgZm9yZ2VfcHJlc2V0X21vZGVscyIpCiAgICAjIFdoZW4gYSBHaXQgcm9sbGJhY2sgcmVtb3ZlZCBidWlsdGluLmpzb24sIG9sZCBjb25maWcga2V5cyBtYXkgc3RpbGwgZXhpc3QuCiAgICAjIFJlY292ZXIgdGhlIGFjdGl2ZSBhcmNoaXRlY3R1cmUgb25seSBmcm9tIGFuIHVuYW1iaWd1b3VzIGNoZWNrcG9pbnQgbWF0Y2guCiAgICBpZiBhY3RpdmVfYXJjaCBpcyBOb25lOgogICAgICAgIHJlY29yZCA9IHJlY29yZHMuZ2V0KGFjdGl2ZSwge30pCiAgICAgICAgY2hlY2twb2ludCA9IHJlY29yZC5nZXQoImNoZWNrcG9pbnQiLCBjZmcuZ2V0KCJzZF9tb2RlbF9jaGVja3BvaW50IikpIGlmIGlzaW5zdGFuY2UocmVjb3JkLCBkaWN0KSBlbHNlIE5vbmUKICAgICAgICBjYW5kaWRhdGVzID0gW2EgZm9yIGEgaW4gYXJjaGVzIGlmIGNoZWNrcG9pbnQgYW5kIGNmZy5nZXQoTU9ERUxfRklFTERTWyJjaGVja3BvaW50Il0gKyBhKSA9PSBjaGVja3BvaW50XQogICAgICAgIGlmIGxlbihjYW5kaWRhdGVzKSA9PSAxOgogICAgICAgICAgICBhY3RpdmVfYXJjaCA9IGNhbmRpZGF0ZXNbMF0KICAgICAgICAgICAgd2FybmluZ3MuYXBwZW5kKCJBY3RpdmUgbGVnYWN5IGFyY2hpdGVjdHVyZSByZWNvdmVyZWQgZnJvbSBjaGVja3BvaW50IG1hdGNoIikKICAgIGlmIGFjdGl2ZV9hcmNoIGlzIE5vbmU6CiAgICAgICAgIyBLZWVwIHZhbGlkIHJldGFpbmVkIGFyY2hpdGVjdHVyZSBzZXR0aW5ncyBhbmQgdXNlIGEgc3VwcG9ydGVkIGRlZmF1bHQuCiAgICAgICAgIyBEbyBub3QgYXNzaWduIGFuIGluY29tcGF0aWJsZSBtb2RlbCBmcm9tIGEgcmVtb3ZlZCBhcmNoaXRlY3R1cmUuCiAgICAgICAgYWN0aXZlX2FyY2ggPSBuZXh0KChhIGZvciBhIGluICgieGwiLCAic2QiKSBpZiBhIGluIGFyY2hlcyksIHNvcnRlZChhcmNoZXMpWzBdKQogICAgICAgIHdhcm5pbmdzLmFwcGVuZCgiQWN0aXZlIHByZXNldCBub3QgcmVwcmVzZW50YWJsZTsgc2VsZWN0ZWQgc3VwcG9ydGVkIGxlZ2FjeSBhcmNoaXRlY3R1cmUgIiArIGFjdGl2ZV9hcmNoKQogICAgIyBPbmUgcHJlc2V0IHBlciBhcmNoaXRlY3R1cmUgaW4gdGhlIG9sZCBzeXN0ZW0uIFRoZSBhY3RpdmUgY3VzdG9tIHByZXNldAogICAgIyB3aW5zIGZvciBpdHMgYXJjaGl0ZWN0dXJlOyBhbGwgb3JpZ2luYWwgZmlsZXMgYXJlIGxlZnQgdW50b3VjaGVkLgogICAgaWYgYWN0aXZlX3ByZXNldCBpcyBub3QgTm9uZToKICAgICAgICBlZmZlY3RpdmVbYWN0aXZlX2FyY2hdID0gYWN0aXZlX3ByZXNldAogICAgY291bnQgPSAwCiAgICBmb3IgYXJjaCwgcCBpbiBlZmZlY3RpdmUuaXRlbXMoKToKICAgICAgICBpZiBhcmNoIG5vdCBpbiBhcmNoZXM6CiAgICAgICAgICAgIHdhcm5pbmdzLmFwcGVuZCgiTmV3IHByZXNldCB1bmF2YWlsYWJsZSBpbiBvbGQgRm9yZ2U6ICIgKyBwWyJuYW1lIl0pCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYgbm90IHAuZ2V0KCJkaXN0aWxsIiwgRmFsc2UpOgogICAgICAgICAgICByZXN1bHRbYXJjaCArICJfc2hvd19zaGlmdCJdID0gYm9vbChwLmdldCgic2hpZnQiLCBGYWxzZSkpCiAgICAgICAgZm9yIG1vZGUsIHByZWZpeCBpbiAoKCJ0MmkiLCAidDJpIiksICgiaHIiLCAidDJpX2hyIiksICgiaTJpIiwgImkyaSIpKToKICAgICAgICAgICAgdmFscyA9IHBbbW9kZV0KICAgICAgICAgICAgIyBQWTMxMyBoYXMgc2VwYXJhdGUgSFIgc3RlcHMvQ0ZHLCBidXQgbm8gcGVyLWFyY2hpdGVjdHVyZSBIUgogICAgICAgICAgICAjIHNhbXBsZXIvc2NoZWR1bGVyL3NpemUvYmF0Y2ggZmllbGRzIGluIGl0cyBvbGQgcHJlc2V0IHJlZ2lzdHJ5LgogICAgICAgICAgICBmaWVsZHMgPSAoInN0ZXAiLCAiY2ZnIikgaWYgbW9kZSA9PSAiaHIiIGVsc2UgRklFTERTCiAgICAgICAgICAgIGZvciBmaWVsZCBpbiBmaWVsZHM6CiAgICAgICAgICAgICAgICBpZiBmaWVsZCBpbiB2YWxzOgogICAgICAgICAgICAgICAgICAgIHJlc3VsdFtmInthcmNofV97cHJlZml4fV97ZmllbGR9Il0gPSB2YWxzW2ZpZWxkXQogICAgICAgICAgICBmaWVsZCA9ICJkY2ZnIiBpZiBwLmdldCgiZGlzdGlsbCIsIEZhbHNlKSBlbHNlICJzaGlmdCIKICAgICAgICAgICAgaWYgZmllbGQgaW4gdmFscyBhbmQgKHAuZ2V0KCJkaXN0aWxsIiwgRmFsc2UpIG9yIHAuZ2V0KCJzaGlmdCIsIEZhbHNlKSk6CiAgICAgICAgICAgICAgICByZXN1bHRbZiJ7YXJjaH1fe3ByZWZpeH1fZGNmZyJdID0gdmFsc1tmaWVsZF0KICAgICAgICByZWMgPSByZWNvcmRzLmdldChwWyJuYW1lIl0sIHt9KQogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKHJlYywgZGljdCk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgbW9kZWwgc2VsZWN0aW9uOiAiICsgcFsibmFtZSJdKQogICAgICAgIGZvciBmaWVsZCwgcHJlZml4IGluIE1PREVMX0ZJRUxEUy5pdGVtcygpOgogICAgICAgICAgICBpZiBmaWVsZCBpbiByZWM6CiAgICAgICAgICAgICAgICBpZiBub3QgbW9kZWxfdmFsdWVfb2soZmllbGQsIHJlY1tmaWVsZF0pOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgbW9kZWwgc2VsZWN0aW9uOiAiICsgcFsibmFtZSJdICsgIi8iICsgZmllbGQpCiAgICAgICAgICAgICAgICByZXN1bHRbcHJlZml4ICsgYXJjaF0gPSByZWNbZmllbGRdCiAgICAgICAgY291bnQgKz0gMQogICAgaWYgbm90IGVmZmVjdGl2ZToKICAgICAgICBpZiBub3QgYW55KGxlZ2FjeV9rZXkoaywgYXJjaGVzKSBmb3IgayBpbiBjZmcpOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJObyBjb21wYXRpYmxlIGxlZ2FjeSBrZXlzIG9yIG5ldyBwcmVzZXQgZmlsZXM7IGRvd25ncmFkZSBzdG9wcGVkIikKICAgICAgICB3YXJuaW5ncy5hcHBlbmQoIk5ldyBwcmVzZXQgZmlsZXMgYWJzZW50OyByZXRhaW5lZCBvbGQgcHJlc2V0IHNldHRpbmdzIHVzZWQiKQogICAgYWN0aXZlX3JlY29yZCA9IHJlY29yZHMuZ2V0KGFjdGl2ZSwge30pIGlmIGFjdGl2ZV9wcmVzZXQgaXMgbm90IE5vbmUgZWxzZSB7fQogICAgZm9yIGZpZWxkLCBwcmVmaXggaW4gTU9ERUxfRklFTERTLml0ZW1zKCk6CiAgICAgICAga2V5ID0gcHJlZml4ICsgYWN0aXZlX2FyY2gKICAgICAgICBpZiBmaWVsZCBpbiBhY3RpdmVfcmVjb3JkIGFuZCBtb2RlbF92YWx1ZV9vayhmaWVsZCwgYWN0aXZlX3JlY29yZFtmaWVsZF0pOgogICAgICAgICAgICByZXN1bHRba2V5XSA9IGFjdGl2ZV9yZWNvcmRbZmllbGRdCiAgICAgICAgaWYga2V5IGluIHJlc3VsdDoKICAgICAgICAgICAgcmVzdWx0W0dMT0JBTFNbZmllbGRdXSA9IHJlc3VsdFtrZXldCiAgICAgICAgZWxpZiBhY3RpdmVfYXJjaCAhPSBhY3RpdmUubG93ZXIoKSBhbmQgYWN0aXZlX3ByZXNldCBpcyBOb25lOgogICAgICAgICAgICByZXN1bHQucG9wKEdMT0JBTFNbZmllbGRdLCBOb25lKQogICAgcmVzdWx0WyJmb3JnZV9wcmVzZXQiXSA9IGFjdGl2ZV9hcmNoCiAgICAjIFJldGFpbiBtb2Rlcm4gcmVjb3JkcyBmb3IgYSBsYXRlciB1cGdyYWRlLiBPbmx5IHRoZSBrbm93biBVSUQgdHJhbnNpdGlvbgogICAgIyBpcyBhbGxvd2VkIHRvIHBhc3MgRm9yZ2UncyB2ZXJzaW9uIGd1YXJkLgogICAgcmVzdWx0WyJWRVJTSU9OX1VJRCJdID0gU09VUkNFCiAgICBtZXNzYWdlcy5hcHBlbmQoZiJSZXZlcnNlIHByZXNldCBtaWdyYXRpb246IHtjb3VudH07IHNlbGVjdGVkOiB7YWN0aXZlX2FyY2h9IikKICAgIG1lc3NhZ2VzLmFwcGVuZChmIlZFUlNJT05fVUlEOiB7VEFSR0VUfSAtPiB7U09VUkNFfSIpCiAgICByZXR1cm4gcmVzdWx0LCBtZXNzYWdlcywgd2FybmluZ3MKCmRlZiBwcmVwYXJlKHJvb3QsIHN5bmNfdWk9RmFsc2UsIHVpX3NlbGVjdGlvbj1Ob25lKToKICAgIHJvb3QgPSBQYXRoKHJvb3QpLmFic29sdXRlKCkKICAgIGNvbmZpZ19wYXRoID0gcm9vdCAvICJjb25maWcuanNvbiIKICAgIGxhdW5jaF9wYXRoID0gcm9vdCAvICJtb2R1bGVzIiAvICJsYXVuY2hfdXRpbHMucHkiCiAgICByZXF1aXJlX3BsYWluKHJvb3QpCiAgICByZXF1aXJlX3BsYWluKGNvbmZpZ19wYXRoKQogICAgdGFyZ2V0X3VpZCA9IGdldF91aWQocmVhZF9zb3VyY2UobGF1bmNoX3BhdGgpKQogICAgc3BlY3MgPSBvcHRpb25fc3BlY3Mocm9vdCkKICAgIGNmZyA9IHJlYWRfanNvbihjb25maWdfcGF0aCwge30sIG9wdGlvbmFsPVRydWUpCiAgICBpZiBub3QgaXNpbnN0YW5jZShjZmcsIGRpY3QpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoImNvbmZpZy5qc29uIG11c3QgYmUgYW4gb2JqZWN0IikKICAgIG9yaWdpbmFsID0gY29weS5kZWVwY29weShjZmcpCiAgICBwcmludCgiU2VsZWN0ZWQgdGFyZ2V0OiIsIHJvb3QpCiAgICBwcmludCgiVGFyZ2V0IFZFUlNJT05fVUlEOiIsIHRhcmdldF91aWQgb3IgIihub3QgZGVjbGFyZWQpIikKICAgIHByaW50KCJTYXZlZCBWRVJTSU9OX1VJRDoiLCBjZmcuZ2V0KCJWRVJTSU9OX1VJRCIsICIobm90IGRlY2xhcmVkKSIpKQogICAgd2FybmluZ3MsIG1lc3NhZ2VzLCB3cml0ZXMgPSBbXSwgW10sIFtdCiAgICBpZiB0YXJnZXRfdWlkID09IFRBUkdFVCBhbmQgY2ZnLmdldCgiVkVSU0lPTl9VSUQiKSA9PSBTT1VSQ0U6CiAgICAgICAgcHJlc2V0cyA9IHJvb3QgLyAicHJlc2V0cyIKICAgICAgICBidWlsdGluLCBvdmVycmlkZXMsIHVzZXIgPSAocHJlc2V0cyAvIG4gZm9yIG4gaW4gKCJidWlsdGluLmpzb24iLCAib3ZlcnJpZGVzLmpzb24iLCAidXNlci5qc29uIikpCiAgICAgICAgZm9yIHBhdGggaW4gKGJ1aWx0aW4sIG92ZXJyaWRlcywgdXNlcik6CiAgICAgICAgICAgIHJlcXVpcmVfcGxhaW4ocGF0aCkKICAgICAgICBleGlzdGluZyA9IHJlYWRfanNvbihvdmVycmlkZXMsIHt9LCBvcHRpb25hbD1UcnVlKQogICAgICAgIGNmZywgbmV3X292ZXJyaWRlcywgY291bnQsIGtlcHQsIHVuc3VwcG9ydGVkID0gY29udmVydCgKICAgICAgICAgICAgY2ZnLCByZWFkX2pzb24oYnVpbHRpbiksIGV4aXN0aW5nLCByZWFkX2pzb24odXNlciwgW10sIG9wdGlvbmFsPVRydWUpKQogICAgICAgIGlmIG5ld19vdmVycmlkZXMgIT0gZXhpc3Rpbmc6CiAgICAgICAgICAgIHdyaXRlcy5hcHBlbmQoKG92ZXJyaWRlcywgc2VyaWFsaXplKG5ld19vdmVycmlkZXMpKSkKICAgICAgICBtZXNzYWdlcy5hcHBlbmQoZiJQcmVzZXQgbWlncmF0aW9uOiB7Y291bnR9OyBleGlzdGluZyBvdmVycmlkZXMgcHJlc2VydmVkOiB7a2VwdH0iKQogICAgICAgIGlmIHVuc3VwcG9ydGVkOgogICAgICAgICAgICB3YXJuaW5ncy5hcHBlbmQoIlVua25vd24gbGVnYWN5IGFyY2hpdGVjdHVyZSBrZXlzIHByZXNlcnZlZDogIiArICIsICIuam9pbih1bnN1cHBvcnRlZCkpCiAgICBlbGlmIHRhcmdldF91aWQgPT0gU09VUkNFIGFuZCBjZmcuZ2V0KCJWRVJTSU9OX1VJRCIpID09IFRBUkdFVDoKICAgICAgICBjZmcsIHJldmVyc2VfbWVzc2FnZXMsIHJldmVyc2Vfd2FybmluZ3MgPSByZXZlcnNlX3ByZXNldHMoY2ZnLCByb290LCByb290KQogICAgICAgIG1lc3NhZ2VzLmV4dGVuZChyZXZlcnNlX21lc3NhZ2VzKQogICAgICAgIHdhcm5pbmdzLmV4dGVuZChyZXZlcnNlX3dhcm5pbmdzKQogICAgZWxpZiB0YXJnZXRfdWlkIGFuZCBjZmcuZ2V0KCJWRVJTSU9OX1VJRCIpICE9IHRhcmdldF91aWQgYW5kIGNvbmZpZ19wYXRoLmV4aXN0cygpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoZiJVbmtub3duIFZFUlNJT05fVUlEIHRyYW5zaXRpb246IHtjZmcuZ2V0KCdWRVJTSU9OX1VJRCcpIXJ9IC0+IHt0YXJnZXRfdWlkIXJ9OyBubyBjaGFuZ2VzIG1hZGUiKQogICAgY2hhbmdlLCB3YXJuID0gYWRhcHRfb3B0aW9ucyhjZmcsIHNwZWNzKQogICAgbWVzc2FnZXMuZXh0ZW5kKGNoYW5nZSkKICAgIHdhcm5pbmdzLmV4dGVuZCh3YXJuKQogICAgZGlycywgY2hhbmdlLCB3YXJuID0gcGF0aF9wbGFuKHJvb3QsIGNmZywgc3BlY3MsIHRhcmdldF9vdXRwdXRfZGlyKHJvb3QpKQogICAgbWVzc2FnZXMuZXh0ZW5kKGNoYW5nZSkKICAgIHdhcm5pbmdzLmV4dGVuZCh3YXJuKQogICAgaWYgY2ZnICE9IG9yaWdpbmFsOgogICAgICAgIHdyaXRlcy5hcHBlbmQoKGNvbmZpZ19wYXRoLCBzZXJpYWxpemUoY2ZnKSkpCiAgICBmb3IgbWVzc2FnZSBpbiBtZXNzYWdlczoKICAgICAgICBwcmludCgiQ0hBTkdFOiIsIG1lc3NhZ2UpCiAgICBmb3IgcGF0aCBpbiBkaXJzOgogICAgICAgIHByaW50KCJDUkVBVEUgRElSRUNUT1JZOiIsIHBhdGgpCiAgICBmb3IgcGF0aCwgXyBpbiB3cml0ZXM6CiAgICAgICAgcHJpbnQoIlVQREFURSBGSUxFOiIsIHBhdGgucmVsYXRpdmVfdG8ocm9vdCkpCiAgICBmb3Igd2FybmluZyBpbiB3YXJuaW5nczoKICAgICAgICBwcmludCgiV0FSTklORzoiLCB3YXJuaW5nKQogICAgaWYgc3luY191aToKICAgICAgICB1aV93cml0ZXMsIF8sIHVpX3dhcm5pbmdzID0gcGxhbl91aV9ib3VuZHMocm9vdCwgdWlfc2VsZWN0aW9uKQogICAgICAgICMgV3JpdGUgdGhlIHZlcnNpb24tYmVhcmluZyBjb3JlIGNvbmZpZyBsYXN0LgogICAgICAgIHdyaXRlcyA9IHVpX3dyaXRlcyArIHdyaXRlcwogICAgICAgIHdhcm5pbmdzLmV4dGVuZCh1aV93YXJuaW5ncykKICAgIHByaW50KCJFeHRlbnNpb24gc2V0dGluZ3MsIG1vZGVscywgcGFja2FnZXMgYW5kIGxhdW5jaGVyIGFyZSBub3QgbW9kaWZpZWQuIikKICAgIHJldHVybiB3cml0ZXMsIGRpcnMsIHdhcm5pbmdzCgoKIyBJbXBvcnQgb25seSBjb3JlLW93bmVkIG9wdGlvbnM7IGNvbmZpZy5qc29uIG1heSBhbHNvIGNvbnRhaW4gdGhpcmQtcGFydHkgb3B0aW9ucy4KRVhURU5TSU9OX0NPTlRST0wgPSB7ImRpc2FibGVkX2V4dGVuc2lvbnMiLCAiZGlzYWJsZWRfZXh0ZW5zaW9uc19idWlsdGluIiwKICAgICAgICAgICAgICAgICAgICAgImRpc2FibGVfYWxsX2V4dGVuc2lvbnMiLCAiZGlzYWJsZV9leHRlbnNpb25fYWNjZXNzIn0KVUlfQ09SRSA9IHsKICAgICJTYW1wbGluZyBNZXRob2QiLCAiU2NoZWR1bGUgVHlwZSIsICJTYW1wbGluZyBTdGVwcyIsICJXaWR0aCIsICJIZWlnaHQiLAogICAgIkJhdGNoIENvdW50IiwgIkJhdGNoIFNpemUiLCAiQ0ZHIFNjYWxlIiwgIkRpc3RpbGxlZCBDRkcgU2NhbGUiLCAiU2VlZCIsCiAgICAiVmFyaWF0aW9uIHNlZWQiLCAiVmFyaWF0aW9uIHN0cmVuZ3RoIiwgIlJlc2l6ZSBzZWVkIGZyb20gd2lkdGgiLAogICAgIlJlc2l6ZSBzZWVkIGZyb20gaGVpZ2h0IiwgIkhpcmVzLiBmaXgiLCAiVXBzY2FsZXIiLCAiSGlyZXMgc3RlcHMiLAogICAgIkRlbm9pc2luZyBzdHJlbmd0aCIsICJVcHNjYWxlIGJ5IiwgIlJlc2l6ZSB3aWR0aCB0byIsICJSZXNpemUgaGVpZ2h0IHRvIiwKICAgICJIaXJlcyBEaXN0aWxsZWQgQ0ZHIFNjYWxlIiwgIkhpcmVzIENGRyBTY2FsZSIsICJIaXJlcyBzYW1wbGluZyBtZXRob2QiLAogICAgIkhpcmVzIHNjaGVkdWxlIHR5cGUiLCAiUmVzaXplIG1vZGUiLCAiTWFzayBibHVyIiwgIk1hc2sgbW9kZSIsCiAgICAiTWFza2VkIGNvbnRlbnQiLCAiSW5wYWludCBhcmVhIiwgIk9ubHkgbWFza2VkIHBhZGRpbmcsIHBpeGVscyIsCiAgICAiUmVmaW5lciIsICJTd2l0Y2ggYXQiLCAiQ2xpcCBza2lwIiwgIlNoaWZ0Igp9CgpkZWYgc2FmZV9qc29uKHBhdGgsIGRlZmF1bHQ9Tm9uZSwgb3B0aW9uYWw9RmFsc2UpOgogICAgcmVxdWlyZV9wbGFpbihwYXRoKQogICAgcmV0dXJuIHJlYWRfanNvbihwYXRoLCBkZWZhdWx0LCBvcHRpb25hbCkKCmRlZiBvYmplY3RfanNvbihwYXRoLCBkZWZhdWx0PU5vbmUsIG9wdGlvbmFsPUZhbHNlKToKICAgIG9iaiA9IHNhZmVfanNvbihwYXRoLCBkZWZhdWx0LCBvcHRpb25hbCkKICAgIGlmIG5vdCBpc2luc3RhbmNlKG9iaiwgZGljdCk6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcihmIkV4cGVjdGVkIEpTT04gb2JqZWN0OiB7cGF0aH0iKQogICAgcmV0dXJuIG9iagoKZGVmIGNvbXBhdGlibGVfdmFsdWUodmFsdWUsIHNwZWMpOgogICAga25vd24sIGRlZmF1bHQsIGNob2ljZXMgPSBzcGVjCiAgICBpZiBrbm93biBhbmQgZGVmYXVsdCBpcyBub3QgTm9uZSBhbmQgdHlwZShkZWZhdWx0KSBpbiAoc3RyLCBib29sLCBpbnQsIGZsb2F0LCBsaXN0LCBkaWN0LCB0dXBsZSk6CiAgICAgICAgZXhwZWN0ZWQgPSBsaXN0IGlmIHR5cGUoZGVmYXVsdCkgaXMgdHVwbGUgZWxzZSB0eXBlKGRlZmF1bHQpCiAgICAgICAgaWYgbm90ICh0eXBlKHZhbHVlKSBpcyBleHBlY3RlZCBvcgogICAgICAgICAgICAgICAgKGV4cGVjdGVkIGluIChmbG9hdCwgaW50KSBhbmQgdHlwZSh2YWx1ZSkgaW4gKGZsb2F0LCBpbnQpKSk6CiAgICAgICAgICAgIHJldHVybiBGYWxzZQogICAgcmV0dXJuIG5vdCAoY2hvaWNlcyBhbmQgaXNpbnN0YW5jZSh2YWx1ZSwgKHN0ciwgaW50LCBmbG9hdCwgYm9vbCkpIGFuZCB2YWx1ZSBub3QgaW4gY2hvaWNlcykKCmRlZiBjb3JlX3VpX2tleShrZXkpOgogICAgcGFydHMgPSBrZXkuc3BsaXQoIi8iKQogICAgaWYgbGVuKHBhcnRzKSA9PSA1IGFuZCBwYXJ0c1s6Ml0gPT0gWyJjdXN0b21zY3JpcHQiLCAic2FtcGxlci5weSJdOgogICAgICAgIHBhcnRzID0gcGFydHNbMjpdCiAgICByZXR1cm4gKGxlbihwYXJ0cykgPT0gMyBhbmQgcGFydHNbMF0gaW4gKCJ0eHQyaW1nIiwgImltZzJpbWciKQogICAgICAgICAgICBhbmQgcGFydHNbMV0gaW4gVUlfQ09SRSBhbmQgcGFydHNbMl0gaW4gKCJ2YWx1ZSIsICJ2aXNpYmxlIikpCgojIFVJIG1ldGFkYXRhIGlzIGRpc3RpbmN0IGZyb20gdXNlci1zZWxlY3RlZCB2YWx1ZXMuIFJlYWQgb25seSBzdGF0aWMgZGVjbGFyYXRpb25zCiMgaW4gdHJ1c3RlZCBjb3JlIHNvdXJjZSBmaWxlcywgd2l0aG91dCBpbXBvcnRpbmcgRm9yZ2UsIEdyYWRpbywgb3IgZXh0ZW5zaW9ucy4KVUlfR0VPTUVUUllfRklFTERTID0gKCJtaW5pbXVtIiwgIm1heGltdW0iLCAic3RlcCIpClNMSURFUl9MQUJFTFMgPSBVSV9DT1JFIHwgeyJTY2FsZSIsICJEZW5vaXNpbmcgU3RyZW5ndGgiLCAiTWFzayB0cmFuc3BhcmVuY3kiLCAiSW1hZ2UgQ0ZHIFNjYWxlIn0KCmRlZiBzdGF0aWNfc2xpZGVyX3NwZWNzKHJvb3QpOgogICAgc3BlY3MsIGFtYmlndW91cywgd2FybmluZ3MgPSB7fSwgc2V0KCksIFtdCiAgICBmb3IgcGF0aCwgaXNfc2FtcGxlciBpbiAoKHJvb3QgLyAibW9kdWxlcyIgLyAidWkucHkiLCBGYWxzZSksCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgKHJvb3QgLyAibW9kdWxlcyIgLyAicHJvY2Vzc2luZ19zY3JpcHRzIiAvICJzYW1wbGVyLnB5IiwgVHJ1ZSkpOgogICAgICAgIGlmIG5vdCBwYXRoLmlzX2ZpbGUoKToKICAgICAgICAgICAgY29udGludWUKICAgICAgICB0cmVlID0gcmVhZF9zb3VyY2UocGF0aCkKICAgICAgICAjIFJlc29sdmUgb25seSBzaW1wbGUgbGl0ZXJhbCBtb2R1bGUgY29uc3RhbnRzLCBuZXZlciBleGVjdXRlIFB5dGhvbi4KICAgICAgICBjb25zdGFudHMgPSB7fQogICAgICAgIGZvciBub2RlIGluIHRyZWUuYm9keToKICAgICAgICAgICAgaWYgaXNpbnN0YW5jZShub2RlLCBhc3QuQXNzaWduKSBhbmQgbGVuKG5vZGUudGFyZ2V0cykgPT0gMSBhbmQgaXNpbnN0YW5jZShub2RlLnRhcmdldHNbMF0sIGFzdC5OYW1lKToKICAgICAgICAgICAgICAgIG9rLCB2YWwgPSBsaXRlcmFsKG5vZGUudmFsdWUpCiAgICAgICAgICAgICAgICBpZiBvazoKICAgICAgICAgICAgICAgICAgICBjb25zdGFudHNbbm9kZS50YXJnZXRzWzBdLmlkXSA9IHZhbAogICAgICAgIGRlZiBzdGF0aWMobm9kZSk6CiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2Uobm9kZSwgYXN0Lk5hbWUpOgogICAgICAgICAgICAgICAgcmV0dXJuIGNvbnN0YW50cy5nZXQobm9kZS5pZCkKICAgICAgICAgICAgcmV0dXJuIGxpdGVyYWwobm9kZSlbMV0gaWYgbm9kZSBpcyBub3QgTm9uZSBlbHNlIE5vbmUKICAgICAgICBmb3Igbm9kZSBpbiBhc3Qud2Fsayh0cmVlKToKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2Uobm9kZSwgYXN0LkNhbGwpIG9yIG5vdCBpc2luc3RhbmNlKG5vZGUuZnVuYywgYXN0LkF0dHJpYnV0ZSk6CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBpZiBub2RlLmZ1bmMuYXR0ciAhPSAiU2xpZGVyIiBvciBub3QgaXNpbnN0YW5jZShub2RlLmZ1bmMudmFsdWUsIGFzdC5OYW1lKSBvciBub2RlLmZ1bmMudmFsdWUuaWQgbm90IGluIHsiZ3IiLCAiZ3JhZGlvIn06CiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBrdyA9IHtrLmFyZzogay52YWx1ZSBmb3IgayBpbiBub2RlLmtleXdvcmRzIGlmIGsuYXJnIGlzIG5vdCBOb25lfQogICAgICAgICAgICBsYWJlbCA9IHN0YXRpYyhrdy5nZXQoImxhYmVsIikpCiAgICAgICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGxhYmVsLCBzdHIpIG9yIGxhYmVsIG5vdCBpbiBTTElERVJfTEFCRUxTOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgZWxlbV9pZCA9IHN0YXRpYyhrdy5nZXQoImVsZW1faWQiKSkKICAgICAgICAgICAgaWYgaXNfc2FtcGxlcjoKICAgICAgICAgICAgICAgICMgVGhlIHN0b2NrIHNhbXBsZXIgZGVjbGFyZXMgb25lIGNvbnRyb2wgZm9yIGJvdGggdGFiIG5hbWVzLgogICAgICAgICAgICAgICAgaWYgbGFiZWwgIT0gIlNhbXBsaW5nIFN0ZXBzIjoKICAgICAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICAgICAgdGFicyA9ICgidHh0MmltZyIsICJpbWcyaW1nIikKICAgICAgICAgICAgZWxpZiBpc2luc3RhbmNlKGVsZW1faWQsIHN0cikgYW5kIGVsZW1faWQuc3RhcnRzd2l0aCgoInR4dDJpbWdfIiwgImltZzJpbWdfIikpOgogICAgICAgICAgICAgICAgdGFicyA9IChlbGVtX2lkLnNwbGl0KCJfIiwgMSlbMF0sKQogICAgICAgICAgICBlbHNlOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgdmFsdWVzID0ge30KICAgICAgICAgICAgZm9yIGluZGV4LCBmaWVsZCBpbiBlbnVtZXJhdGUoVUlfR0VPTUVUUllfRklFTERTKToKICAgICAgICAgICAgICAgICMgR3JhZGlvIFNsaWRlciB1c2VzIHBvc2l0aW9uYWwgbWluL21heDsgc3RlcCBpcyBrZXl3b3JkLW9ubHkuCiAgICAgICAgICAgICAgICBleHByID0ga3cuZ2V0KGZpZWxkKQogICAgICAgICAgICAgICAgaWYgZXhwciBpcyBOb25lIGFuZCBpbmRleCA8IDIgYW5kIGxlbihub2RlLmFyZ3MpID4gaW5kZXg6CiAgICAgICAgICAgICAgICAgICAgZXhwciA9IG5vZGUuYXJnc1tpbmRleF0KICAgICAgICAgICAgICAgIHZhbCA9IHN0YXRpYyhleHByKQogICAgICAgICAgICAgICAgaWYgaXNfbnVtYmVyKHZhbCkgYW5kIChmaWVsZCAhPSAic3RlcCIgb3IgdmFsID4gMCk6CiAgICAgICAgICAgICAgICAgICAgdmFsdWVzW2ZpZWxkXSA9IHZhbAogICAgICAgICAgICBmb3IgdGFiIGluIHRhYnM6CiAgICAgICAgICAgICAgICBrZXkgPSBmInt0YWJ9L3tsYWJlbH0iCiAgICAgICAgICAgICAgICBpZiBpc19zYW1wbGVyOgogICAgICAgICAgICAgICAgICAgIGtleSA9ICJjdXN0b21zY3JpcHQvc2FtcGxlci5weS8iICsga2V5CiAgICAgICAgICAgICAgICBpZiBrZXkgaW4gc3BlY3MgYW5kIHNwZWNzW2tleV0gIT0gdmFsdWVzOgogICAgICAgICAgICAgICAgICAgIGFtYmlndW91cy5hZGQoa2V5KQogICAgICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgICAgICBzcGVjc1trZXldID0gdmFsdWVzCiAgICBmb3Iga2V5IGluIHNvcnRlZChhbWJpZ3VvdXMpOgogICAgICAgIHNwZWNzLnBvcChrZXksIE5vbmUpCiAgICAgICAgd2FybmluZ3MuYXBwZW5kKCJBbWJpZ3VvdXMgY29yZSBzbGlkZXIgZGVjbGFyYXRpb25zOyBrZXB0IHVuY2hhbmdlZDogIiArIGtleSkKICAgIHJldHVybiBzcGVjcywgd2FybmluZ3MKCmRlZiBzbGlkZXJfb25fZ3JpZCh2YWx1ZSwgbG93LCBzdGVwKToKICAgIGlmIG5vdCBhbGwoaXNfbnVtYmVyKHgpIGZvciB4IGluICh2YWx1ZSwgbG93LCBzdGVwKSkgb3Igc3RlcCA8PSAwOgogICAgICAgIHJldHVybiBOb25lCiAgICBuID0gKHZhbHVlIC0gbG93KSAvIHN0ZXAKICAgIHJldHVybiBhYnMobiAtIHJvdW5kKG4pKSA8PSAxZS03IGlmIGlzX251bWJlcihuKSBlbHNlIEZhbHNlCgpkZWYgcGxhbl91aV9ib3VuZHMocm9vdCwgc2VsZWN0aW9uPU5vbmUpOgogICAgcm9vdCA9IFBhdGgocm9vdCkuYWJzb2x1dGUoKQogICAgcGF0aCA9IHJvb3QgLyAidWktY29uZmlnLmpzb24iCiAgICByZXF1aXJlX3BsYWluKHBhdGgpCiAgICBpZiBub3QgcGF0aC5pc19maWxlKCk6CiAgICAgICAgcHJpbnQoIkNIQU5HRTogTm8gc2F2ZWQgVUkgY29uZmlnOyBGb3JnZSB3aWxsIGdlbmVyYXRlIGl0cyBvd24gZGVmYXVsdHMuIikKICAgICAgICByZXR1cm4gW10sIFtdLCBbXQogICAgaWYgcGF0aC5zdGF0KCkuc3Rfc2l6ZSA+IDMyICogMTAyNCAqIDEwMjQ6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiVUkgY29uZmlnIGlzIHRvbyBsYXJnZSIpCiAgICBkZWYgdW5pcXVlKHBhaXJzKToKICAgICAgICByZXN1bHQgPSB7fQogICAgICAgIGZvciBrZXksIHZhbHVlIGluIHBhaXJzOgogICAgICAgICAgICBpZiBrZXkgaW4gcmVzdWx0OgogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiRHVwbGljYXRlIFVJIGNvbmZpZ3VyYXRpb24ga2V5OiAiICsga2V5KQogICAgICAgICAgICByZXN1bHRba2V5XSA9IHZhbHVlCiAgICAgICAgcmV0dXJuIHJlc3VsdAogICAgb3JpZ2luYWwgPSBqc29uLmxvYWRzKHBhdGgucmVhZF90ZXh0KGVuY29kaW5nPSJ1dGYtOC1zaWciKSwgb2JqZWN0X3BhaXJzX2hvb2s9dW5pcXVlKQogICAgaWYgbm90IGlzaW5zdGFuY2Uob3JpZ2luYWwsIGRpY3QpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVJIGNvbmZpZyBtdXN0IGJlIGEgSlNPTiBvYmplY3QiKQogICAgZGF0YSA9IGNvcHkuZGVlcGNvcHkob3JpZ2luYWwpCiAgICBzcGVjcywgd2FybmluZ3MgPSBzdGF0aWNfc2xpZGVyX3NwZWNzKHJvb3QpCiAgICBpZiBub3Qgc3BlY3M6CiAgICAgICAgd2FybmluZ3MuYXBwZW5kKCJObyB1bmFtYmlndW91cyBzdGF0aWMgY29yZSBzbGlkZXJzIGZvdW5kOyBVSSBjb25maWcgbGVmdCB1bmNoYW5nZWQuIikKICAgIGNoYW5nZXMgPSBbXQogICAgZm9yIHByZWZpeCwgZmllbGRzIGluIHNvcnRlZChzcGVjcy5pdGVtcygpKToKICAgICAgICBpZiBzZWxlY3Rpb24gaXMgbm90IE5vbmUgYW5kIHByZWZpeCBub3QgaW4gc2VsZWN0aW9uOgogICAgICAgICAgICBjb250aW51ZQogICAgICAgICMgRG8gbm90IGFkZCBhIHNldHRpbmcgRm9yZ2UgaGFzIGludGVudGlvbmFsbHkgc3RvcHBlZCBwZXJzaXN0aW5nLgogICAgICAgIGVkaXRzID0ge2ZpZWxkOiB2YWwgZm9yIGZpZWxkLCB2YWwgaW4gZmllbGRzLml0ZW1zKCkKICAgICAgICAgICAgICAgICBpZiBwcmVmaXggKyAiLyIgKyBmaWVsZCBpbiBvcmlnaW5hbAogICAgICAgICAgICAgICAgIGFuZCBpc19udW1iZXIob3JpZ2luYWxbcHJlZml4ICsgIi8iICsgZmllbGRdKQogICAgICAgICAgICAgICAgIGFuZCBvcmlnaW5hbFtwcmVmaXggKyAiLyIgKyBmaWVsZF0gIT0gdmFsfQogICAgICAgIGlmIG5vdCBlZGl0czoKICAgICAgICAgICAgY29udGludWUKICAgICAgICBkZWYgY3VycmVudChmaWVsZCk6CiAgICAgICAgICAgIHJldHVybiBvcmlnaW5hbC5nZXQocHJlZml4ICsgIi8iICsgZmllbGQsIGZpZWxkcy5nZXQoZmllbGQpKQogICAgICAgIGxvdywgaGlnaCwgc3RlcCA9IFtlZGl0cy5nZXQoaywgY3VycmVudChrKSkgZm9yIGsgaW4gVUlfR0VPTUVUUllfRklFTERTXQogICAgICAgIHZhbHVlX2tleSA9IHByZWZpeCArICIvdmFsdWUiCiAgICAgICAgc2F2ZWQgPSBvcmlnaW5hbC5nZXQodmFsdWVfa2V5KQogICAgICAgIGlmICgoaXNfbnVtYmVyKGxvdykgYW5kIGlzX251bWJlcihoaWdoKSBhbmQgbG93ID4gaGlnaCkKICAgICAgICAgICAgICAgIG9yICh2YWx1ZV9rZXkgaW4gb3JpZ2luYWwgYW5kIHNhdmVkIGlzIG5vdCBOb25lIGFuZCBub3QgaXNfbnVtYmVyKHNhdmVkKSkKICAgICAgICAgICAgICAgIG9yIChpc19udW1iZXIoc2F2ZWQpIGFuZCAoKGlzX251bWJlcihsb3cpIGFuZCBzYXZlZCA8IGxvdykgb3IKICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgKGlzX251bWJlcihoaWdoKSBhbmQgc2F2ZWQgPiBoaWdoKSkpKToKICAgICAgICAgICAgd2FybmluZ3MuYXBwZW5kKCJTYXZlZCB1c2VyIHZhbHVlIG9yIHJhbmdlIGNvbmZsaWN0cyB3aXRoIHRhcmdldCBib3VuZHM7IGtlcHQgdW5jaGFuZ2VkOiAiICsgcHJlZml4KQogICAgICAgICAgICBjb250aW51ZQogICAgICAgIGlmIG5vdCBpc19udW1iZXIoc2F2ZWQpIGFuZCAoCiAgICAgICAgICAgICgibWluaW11bSIgaW4gZWRpdHMgYW5kIGxvdyA+IGN1cnJlbnQoIm1pbmltdW0iKSkgb3IKICAgICAgICAgICAgKCJtYXhpbXVtIiBpbiBlZGl0cyBhbmQgaGlnaCA8IGN1cnJlbnQoIm1heGltdW0iKSkgb3IKICAgICAgICAgICAgKCJzdGVwIiBpbiBlZGl0cyBhbmQgc3RlcCA+IGN1cnJlbnQoInN0ZXAiKSkKICAgICAgICApOgogICAgICAgICAgICB3YXJuaW5ncy5hcHBlbmQoIkNhbm5vdCB2ZXJpZnkgY3VycmVudCBwcmVzZXQtY29udHJvbGxlZCB2YWx1ZSBhZ2FpbnN0IG5hcnJvd2VyIGJvdW5kczsga2VwdCB1bmNoYW5nZWQ6ICIgKyBwcmVmaXgpCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYgaXNfbnVtYmVyKHNhdmVkKToKICAgICAgICAgICAgb2xkX2dyaWQgPSBzbGlkZXJfb25fZ3JpZChzYXZlZCwgY3VycmVudCgibWluaW11bSIpLCBjdXJyZW50KCJzdGVwIikpCiAgICAgICAgICAgIG5ld19ncmlkID0gc2xpZGVyX29uX2dyaWQoc2F2ZWQsIGxvdywgc3RlcCkKICAgICAgICAgICAgaWYgb2xkX2dyaWQgaXMgVHJ1ZSBhbmQgbmV3X2dyaWQgaXMgRmFsc2U6CiAgICAgICAgICAgICAgICB3YXJuaW5ncy5hcHBlbmQoIk5ldyBzbGlkZXIgc3RlcCBjb3VsZCByb3VuZCBhIHZhbGlkIHNhdmVkIHVzZXIgdmFsdWU7IGtlcHQgdW5jaGFuZ2VkOiAiICsgcHJlZml4KQogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICBmb3IgZmllbGQsIHZhbCBpbiBlZGl0cy5pdGVtcygpOgogICAgICAgICAgICBrZXkgPSBwcmVmaXggKyAiLyIgKyBmaWVsZAogICAgICAgICAgICBjaGFuZ2VzLmFwcGVuZChmIlVJIHtrZXl9OiB7b3JpZ2luYWxba2V5XX0gLT4ge3ZhbH0iKQogICAgICAgICAgICBkYXRhW2tleV0gPSB2YWwKICAgICMgSW52YXJpYW50OiBubyB2YWx1ZSwgdmlzaWJpbGl0eSwgZXh0ZW5zaW9uIG9yIG90aGVyIGZpZWxkIGlzIG1vZGlmaWVkLgogICAgaWYgc2V0KGRhdGEpICE9IHNldChvcmlnaW5hbCkgb3IgYW55KAogICAgICAgIGRhdGFba10gIT0gb3JpZ2luYWxba10gYW5kIChrLnJzcGxpdCgiLyIsIDEpWzBdIG5vdCBpbiBzcGVjcyBvcgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBrLnJzcGxpdCgiLyIsIDEpWy0xXSBub3QgaW4gVUlfR0VPTUVUUllfRklFTERTKQogICAgICAgIGZvciBrIGluIG9yaWdpbmFsCiAgICApOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVuZXhwZWN0ZWQgVUkgY2hhbmdlOyBub3RoaW5nIHdyaXR0ZW4iKQogICAgZm9yIG1zZyBpbiBjaGFuZ2VzOgogICAgICAgIHByaW50KCJDSEFOR0U6IiwgbXNnKQogICAgZm9yIG1zZyBpbiB3YXJuaW5nczoKICAgICAgICBwcmludCgiV0FSTklORzoiLCBtc2cpCiAgICB3cml0ZXMgPSBbKHBhdGgsIHNlcmlhbGl6ZShkYXRhKSldIGlmIGRhdGEgIT0gb3JpZ2luYWwgZWxzZSBbXQogICAgaWYgd3JpdGVzOgogICAgICAgIHByaW50KCJVUERBVEUgRklMRToiLCBwYXRoLm5hbWUpCiAgICBwcmludCgiVUkgYm91bmRzIG9ubHk6IHNhdmVkIHZhbHVlcyBhbmQgdmlzaWJpbGl0eSwgZXh0ZW5zaW9uIGVudHJpZXMsIGNvbmZpZy5qc29uIGFuZCBwcmVzZXRzIGFyZSBub3QgcmV3cml0dGVuIGJ5IHRoaXMgc3RlcC4iKQogICAgcmV0dXJuIHdyaXRlcywgW10sIHdhcm5pbmdzCgpkZWYgb2xkX2FyY2hlcyhyb290KToKICAgICMgTGl0ZXJhbCBtZW1iZXJzIG9mIHRoZSBvbGQgY29yZSBQcmVzZXRBcmNoIGVudW0gKG5vIGNvZGUgZXhlY3V0aW9uKS4KICAgIHBhdGggPSByb290IC8gIm1vZHVsZXNfZm9yZ2UiIC8gInByZXNldHMucHkiCiAgICBpZiBub3QgcGF0aC5pc19maWxlKCk6CiAgICAgICAgcmV0dXJuIHNldCgpCiAgICByZXN1bHQgPSBzZXQoKQogICAgZm9yIG5vZGUgaW4gYXN0LndhbGsocmVhZF9zb3VyY2UocGF0aCkpOgogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKG5vZGUsIGFzdC5DbGFzc0RlZikgb3Igbm9kZS5uYW1lICE9ICJQcmVzZXRBcmNoIjoKICAgICAgICAgICAgY29udGludWUKICAgICAgICBmb3IgaXRlbSBpbiBub2RlLmJvZHk6CiAgICAgICAgICAgIGlmIGlzaW5zdGFuY2UoaXRlbSwgKGFzdC5Bc3NpZ24sIGFzdC5Bbm5Bc3NpZ24pKToKICAgICAgICAgICAgICAgIG5hbWVzID0gaXRlbS50YXJnZXRzIGlmIGlzaW5zdGFuY2UoaXRlbSwgYXN0LkFzc2lnbikgZWxzZSBbaXRlbS50YXJnZXRdCiAgICAgICAgICAgICAgICByZXN1bHQudXBkYXRlKG4uaWQubG93ZXIoKSBmb3IgbiBpbiBuYW1lcyBpZiBpc2luc3RhbmNlKG4sIGFzdC5OYW1lKSBhbmQgbm90IG4uaWQuc3RhcnRzd2l0aCgiXyIpKQogICAgICAgICAgICAgICAgdmFsID0gaXRlbS52YWx1ZQogICAgICAgICAgICAgICAgaWYgaXNpbnN0YW5jZSh2YWwsIGFzdC5Db25zdGFudCkgYW5kIGlzaW5zdGFuY2UodmFsLnZhbHVlLCBzdHIpOgogICAgICAgICAgICAgICAgICAgIHJlc3VsdC5hZGQodmFsLnZhbHVlLmxvd2VyKCkpCiAgICByZXR1cm4gcmVzdWx0CgpkZWYgbGVnYWN5X2tleShrZXksIGFyY2hlcyk6CiAgICBmb3IgYXJjaCBpbiBhcmNoZXM6CiAgICAgICAgaWYga2V5ID09IGFyY2ggKyAiX3Nob3dfc2hpZnQiOgogICAgICAgICAgICByZXR1cm4gVHJ1ZQogICAgICAgIGlmIGtleSBpbiB7cHJlZml4ICsgYXJjaCBmb3IgcHJlZml4IGluIE1PREVMX0ZJRUxEUy52YWx1ZXMoKX06CiAgICAgICAgICAgIHJldHVybiBUcnVlCiAgICAgICAgaWYgcmUuZnVsbG1hdGNoKHJlLmVzY2FwZShhcmNoKSArIHIiXyg/OnQyaXx0MmlfaHJ8aTJpKV8oPzpzYW1wbGVyfHNjaGVkdWxlcnxzdGVwfGNmZ3xkY2ZnfHNoaWZ0fHdpZHRofGhlaWdodHxiYXRjaF9zaXplKSIsIGtleSk6CiAgICAgICAgICAgIHJldHVybiBUcnVlCiAgICByZXR1cm4gRmFsc2UKCmRlZiByZWJhc2VfaW1wb3J0ZWRfcGF0aCh2YWx1ZSwgc291cmNlLCByb290LCBrZXksIG91dHB1dF9uYW1lKToKICAgIGlmIG5vdCBpc2luc3RhbmNlKHZhbHVlLCBzdHIpIG9yIG5vdCB2YWx1ZToKICAgICAgICByZXR1cm4gdmFsdWUKICAgIHAgPSBQYXRoKHZhbHVlKQogICAgaWYgcC5kcml2ZSBhbmQgbm90IHAuaXNfYWJzb2x1dGUoKSBvciAob3MubmFtZSA9PSAibnQiIGFuZCBwLmFuY2hvciBhbmQgbm90IHAuaXNfYWJzb2x1dGUoKSk6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiQW1iaWd1b3VzIGRyaXZlLXJlbGF0aXZlIHBhdGgiKQogICAgYWJzb2x1dGUgPSBQYXRoKG9zLnBhdGguYWJzcGF0aChwIGlmIHAuaXNfYWJzb2x1dGUoKSBlbHNlIHNvdXJjZSAvIHApKQogICAgaWYgaXNfaW5zaWRlKHNvdXJjZSwgYWJzb2x1dGUpOgogICAgICAgIHJlbCA9IGFic29sdXRlLnJlbGF0aXZlX3RvKHNvdXJjZSkKICAgICAgICBpZiBrZXkuc3RhcnRzd2l0aCgib3V0ZGlyXyIpIGFuZCBvdXRwdXRfbmFtZSBhbmQgcmVsLnBhcnRzIGFuZCByZWwucGFydHNbMF0ubG93ZXIoKSBpbiAoIm91dHB1dCIsICJvdXRwdXRzIik6CiAgICAgICAgICAgIHJlbCA9IFBhdGgob3V0cHV0X25hbWUsICpyZWwucGFydHNbMTpdKQogICAgICAgIGlmIG5vdCByZWwucGFydHM6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlBhdGggcG9pbnRzIHRvIHRoZSBzb3VyY2Ugcm9vdCIpCiAgICAgICAgcmV0dXJuIHN0cihyZWwpCiAgICBpZiBub3QgYWJzb2x1dGUuaXNfZGlyKCk6CiAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiRXh0ZXJuYWwgZGlyZWN0b3J5IGlzIG1pc3NpbmciKQogICAgcmV0dXJuIHN0cihhYnNvbHV0ZSkKCmRlZiBwcmVwYXJlX3RyYW5zZmVyKHJvb3QsIHNvdXJjZSwgc3luY191aT1GYWxzZSwgdWlfc2VsZWN0aW9uPU5vbmUpOgogICAgcm9vdCwgc291cmNlID0gUGF0aChyb290KS5hYnNvbHV0ZSgpLCBQYXRoKHNvdXJjZSkuYWJzb2x1dGUoKQogICAgcmVxdWlyZV9wbGFpbihyb290KTsgcmVxdWlyZV9wbGFpbihzb3VyY2UpCiAgICBpZiByb290LnJlc29sdmUoKSA9PSBzb3VyY2UucmVzb2x2ZSgpIG9yIGlzX2luc2lkZShyb290LCBzb3VyY2UpIG9yIGlzX2luc2lkZShzb3VyY2UsIHJvb3QpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlNvdXJjZSBhbmQgZGVzdGluYXRpb24gbXVzdCBiZSBzZXBhcmF0ZSBpbnN0YWxsYXRpb25zIikKICAgIHRhcmdldF9zcGVjLCBzb3VyY2Vfc3BlYyA9IG9wdGlvbl9zcGVjcyhyb290KSwgb3B0aW9uX3NwZWNzKHNvdXJjZSkKICAgIHRhcmdldF91aWQgPSBnZXRfdWlkKHJlYWRfc291cmNlKHJvb3QgLyAibW9kdWxlcyIgLyAibGF1bmNoX3V0aWxzLnB5IikpCiAgICBjb25maWdfcGF0aCA9IHJvb3QgLyAiY29uZmlnLmpzb24iCiAgICBjZmdfb3JpZ2luYWwgPSBvYmplY3RfanNvbihjb25maWdfcGF0aCwge30sIFRydWUpCiAgICBpbmNvbWluZyA9IG9iamVjdF9qc29uKHNvdXJjZSAvICJjb25maWcuanNvbiIpCiAgICAjIEtlZXAgdGFyZ2V0IGV4dGVuc2lvbiBrZXlzLCBhbmQgYWRhcHQgaXRzIG93biBvbGQgY29uZmlndXJhdGlvbiBpbiBtZW1vcnkuCiAgICBwbGFubmVkLCBfLCBfID0gcHJlcGFyZShyb290LCBzeW5jX3VpPXN5bmNfdWksIHVpX3NlbGVjdGlvbj11aV9zZWxlY3Rpb24pCiAgICB3cml0ZXMgPSBkaWN0KHBsYW5uZWQpCiAgICBjZmcgPSBqc29uLmxvYWRzKHdyaXRlc1tjb25maWdfcGF0aF0pIGlmIGNvbmZpZ19wYXRoIGluIHdyaXRlcyBlbHNlIGNvcHkuZGVlcGNvcHkoY2ZnX29yaWdpbmFsKQogICAgaWYgdGFyZ2V0X3VpZCBhbmQgY2ZnLmdldCgiVkVSU0lPTl9VSUQiKSBub3QgaW4gKE5vbmUsIHRhcmdldF91aWQpOgogICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVua25vd24gZGVzdGluYXRpb24gVkVSU0lPTl9VSUQgdHJhbnNpdGlvbjsgYWRhcHQgdGhlIGRlc3RpbmF0aW9uIGZpcnN0IikKICAgIHNvdXJjZV91aWQgPSBpbmNvbWluZy5nZXQoIlZFUlNJT05fVUlEIikKICAgIHNvdXJjZV9jb3VudCwgc2tpcHBlZCA9IDAsIFtdCiAgICBvdXRwdXRfbmFtZSA9IHRhcmdldF9vdXRwdXRfZGlyKHJvb3QpCiAgICAjIEtub3duIGNvbXBhdGliaWxpdHkgY29udmVyc2lvbiBydW5zIG9ubHkgb24gYSBjb3B5LgogICAgbm9ybWFsaXplZCA9IGNvcHkuZGVlcGNvcHkoaW5jb21pbmcpCiAgICBpZiAicXVpY2tzZXR0aW5nc19hY2NvcmRpb24iIGluIG5vcm1hbGl6ZWQgYW5kICJxdWlja3NldHRpbmdzX2FjY29yZGlvbiIgaW4gdGFyZ2V0X3NwZWM6CiAgICAgICAgYWRhcHRfb3B0aW9ucyhub3JtYWxpemVkLCB7InF1aWNrc2V0dGluZ3NfYWNjb3JkaW9uIjogdGFyZ2V0X3NwZWNbInF1aWNrc2V0dGluZ3NfYWNjb3JkaW9uIl19KQogICAgZm9yIGtleSBpbiBzb3J0ZWQoc2V0KGluY29taW5nKSAmIHNldChzb3VyY2Vfc3BlYykgJiBzZXQodGFyZ2V0X3NwZWMpKToKICAgICAgICBpZiBrZXkgaW4gRVhURU5TSU9OX0NPTlRST0wgb3Iga2V5IGluICgiVkVSU0lPTl9VSUQiLCAiZm9yZ2VfcHJlc2V0IiwgImZvcmdlX3ByZXNldF9tb2RlbHMiKToKICAgICAgICAgICAgY29udGludWUKICAgICAgICB2YWwgPSBub3JtYWxpemVkW2tleV0KICAgICAgICBpZiBub3QgY29tcGF0aWJsZV92YWx1ZSh2YWwsIHRhcmdldF9zcGVjW2tleV0pOgogICAgICAgICAgICBza2lwcGVkLmFwcGVuZChrZXkpCiAgICAgICAgICAgIGNvbnRpbnVlCiAgICAgICAgaWYga2V5IGluIFBBVEhfS0VZUzoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgdmFsID0gcmViYXNlX2ltcG9ydGVkX3BhdGgodmFsLCBzb3VyY2UsIHJvb3QsIGtleSwgb3V0cHV0X25hbWUpCiAgICAgICAgICAgIGV4Y2VwdCBWYWx1ZUVycm9yOgogICAgICAgICAgICAgICAgc2tpcHBlZC5hcHBlbmQoa2V5KQogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICBlbGlmIGlzaW5zdGFuY2UodmFsLCBzdHIpIGFuZCB2YWwgYW5kIFBhdGgodmFsKS5pc19hYnNvbHV0ZSgpIGFuZCBpc19pbnNpZGUoc291cmNlLCBQYXRoKHZhbCkpOgogICAgICAgICAgICAjIERvIG5vdCBzaWxlbnRseSBtYWtlIGRlc3RpbmF0aW9uIHJlbHkgb24gZmlsZXMgaW4gYW5vdGhlciBpbnN0YWxsYXRpb24uCiAgICAgICAgICAgIHNraXBwZWQuYXBwZW5kKGtleSkKICAgICAgICAgICAgY29udGludWUKICAgICAgICBpZiBrZXkgPT0gInF1aWNrc2V0dGluZ3NfbGlzdCIgYW5kIGlzaW5zdGFuY2UodmFsLCBsaXN0KToKICAgICAgICAgICAgcHJpb3IgPSBjZmcuZ2V0KGtleSwgW10pCiAgICAgICAgICAgIHByaW9yID0gcHJpb3IgaWYgaXNpbnN0YW5jZShwcmlvciwgbGlzdCkgZWxzZSBbXQogICAgICAgICAgICB2YWwgPSBsaXN0KGRpY3QuZnJvbWtleXMoW3ggZm9yIHggaW4gdmFsIGlmIGlzaW5zdGFuY2UoeCwgc3RyKSBhbmQgeCBpbiB0YXJnZXRfc3BlY10gKwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgW3ggZm9yIHggaW4gcHJpb3IgaWYgaXNpbnN0YW5jZSh4LCBzdHIpIGFuZCB4IG5vdCBpbiB0YXJnZXRfc3BlY10pKQogICAgICAgIGlmIGNmZy5nZXQoa2V5LCBvYmplY3QoKSkgIT0gdmFsOgogICAgICAgICAgICBjZmdba2V5XSA9IHZhbAogICAgICAgICAgICBzb3VyY2VfY291bnQgKz0gMQogICAgIyBQcmVzZXJ2ZSB0aGUgZGVzdGluYXRpb24gVUlEOyBuZXZlciBjb3B5IGFuIHVua25vd24gVUlEIGZyb20gdGhlIHNvdXJjZS4KICAgIGlmIHRhcmdldF91aWQgYW5kIChjZmcgb3Igc291cmNlX2NvdW50KToKICAgICAgICBjZmdbIlZFUlNJT05fVUlEIl0gPSB0YXJnZXRfdWlkCiAgICBwcmVzZXRfY291bnQgPSAwCiAgICBpZiB0YXJnZXRfdWlkID09IFRBUkdFVCBhbmQgc291cmNlX3VpZCBpbiAoU09VUkNFLCBUQVJHRVQpOgogICAgICAgIHByZXNldF9kaXIgPSByb290IC8gInByZXNldHMiCiAgICAgICAgYnVpbHRpbiA9IHNhZmVfanNvbihwcmVzZXRfZGlyIC8gImJ1aWx0aW4uanNvbiIpCiAgICAgICAgZm9yIHAgaW4gYnVpbHRpbjoKICAgICAgICAgICAgY2hlY2tfcHJlc2V0KHApCiAgICAgICAgYnVpbHQgPSB7cFsiYXJjaCJdOiBwIGZvciBwIGluIGJ1aWx0aW59CiAgICAgICAgb3AsIHVwID0gcHJlc2V0X2RpciAvICJvdmVycmlkZXMuanNvbiIsIHByZXNldF9kaXIgLyAidXNlci5qc29uIgogICAgICAgIGRlc3Rfb3ZlcnJpZGVzID0ganNvbi5sb2Fkcyh3cml0ZXNbb3BdKSBpZiBvcCBpbiB3cml0ZXMgZWxzZSBvYmplY3RfanNvbihvcCwge30sIFRydWUpCiAgICAgICAgZGVzdF91c2VycyA9IHNhZmVfanNvbih1cCwgW10sIFRydWUpCiAgICAgICAgaWYgaXNpbnN0YW5jZShkZXN0X3VzZXJzLCBkaWN0KToKICAgICAgICAgICAgZGVzdF91c2VycyA9IFtkZXN0X3VzZXJzXQogICAgICAgIGlmIG5vdCBpc2luc3RhbmNlKGRlc3RfdXNlcnMsIGxpc3QpOgogICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJJbnZhbGlkIGRlc3RpbmF0aW9uIHVzZXIgcHJlc2V0cyIpCiAgICAgICAgZm9yIHAgaW4gZGVzdF91c2VyczoKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UocCwgZGljdCkgb3Igbm90IGlzaW5zdGFuY2UocC5nZXQoIm5hbWUiKSwgc3RyKToKICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgZGVzdGluYXRpb24gdXNlciBwcmVzZXQiKQogICAgICAgIGlmIHNvdXJjZV91aWQgPT0gU09VUkNFOgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBjb252ZXJ0ZWQsIHNvdXJjZV9vdmVycmlkZXMsIF8sIF8sIHVua25vd24gPSBjb252ZXJ0KGluY29taW5nLCBidWlsdGluLCB7fSwgW10pCiAgICAgICAgICAgICAgICBmb3IgYXJjaCBpbiB1bmtub3duOgogICAgICAgICAgICAgICAgICAgIHNraXBwZWQuYXBwZW5kKCJsZWdhY3kgcHJlc2V0ICIgKyBhcmNoKQogICAgICAgICAgICBleGNlcHQgVmFsdWVFcnJvciBhcyBleGM6CiAgICAgICAgICAgICAgICBwcmludCgiV0FSTklORzogbGVnYWN5IHByZXNldCBjb252ZXJzaW9uIHNraXBwZWQ6IiwgZXhjKQogICAgICAgICAgICAgICAgY29udmVydGVkLCBzb3VyY2Vfb3ZlcnJpZGVzID0ge30sIHt9CiAgICAgICAgICAgIHNvdXJjZV91c2VycyA9IFtdCiAgICAgICAgZWxzZToKICAgICAgICAgICAgY29udmVydGVkID0gaW5jb21pbmcKICAgICAgICAgICAgc291cmNlX292ZXJyaWRlcyA9IG9iamVjdF9qc29uKHNvdXJjZSAvICJwcmVzZXRzIiAvICJvdmVycmlkZXMuanNvbiIsIHt9LCBUcnVlKQogICAgICAgICAgICBzb3VyY2VfdXNlcnMgPSBzYWZlX2pzb24oc291cmNlIC8gInByZXNldHMiIC8gInVzZXIuanNvbiIsIFtdLCBUcnVlKQogICAgICAgICAgICBpZiBpc2luc3RhbmNlKHNvdXJjZV91c2VycywgZGljdCk6CiAgICAgICAgICAgICAgICBzb3VyY2VfdXNlcnMgPSBbc291cmNlX3VzZXJzXQogICAgICAgICAgICBpZiBub3QgaXNpbnN0YW5jZShzb3VyY2VfdXNlcnMsIGxpc3QpOgogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiSW52YWxpZCBzb3VyY2UgdXNlciBwcmVzZXRzIikKICAgICAgICBtZXJnZWRfb3ZlcnJpZGVzID0gY29weS5kZWVwY29weShkZXN0X292ZXJyaWRlcykKICAgICAgICBtZXJnZWRfdXNlcnMgPSBjb3B5LmRlZXBjb3B5KGRlc3RfdXNlcnMpCiAgICAgICAgZm9yIGFyY2gsIHAgaW4gc291cmNlX292ZXJyaWRlcy5pdGVtcygpOgogICAgICAgICAgICB0cnk6CiAgICAgICAgICAgICAgICBjaGVja19wcmVzZXQocCkKICAgICAgICAgICAgICAgIGlmIGFyY2ggbm90IGluIGJ1aWx0IG9yIHBbImFyY2giXSAhPSBhcmNoOgogICAgICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkFyY2hpdGVjdHVyZSB1bmF2YWlsYWJsZSIpCiAgICAgICAgICAgICAgICBvdGhlcnMgPSB7bWVyZ2VkX292ZXJyaWRlcy5nZXQoYSwgdilbIm5hbWUiXSBmb3IgYSwgdiBpbiBidWlsdC5pdGVtcygpIGlmIGEgIT0gYXJjaH0KICAgICAgICAgICAgICAgIG90aGVycy51cGRhdGUodlsibmFtZSJdIGZvciB2IGluIG1lcmdlZF91c2VycykKICAgICAgICAgICAgICAgIGlmIHBbIm5hbWUiXSBpbiBvdGhlcnM6CiAgICAgICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTmFtZSBjb25mbGljdCIpCiAgICAgICAgICAgIGV4Y2VwdCAoVmFsdWVFcnJvciwgS2V5RXJyb3IsIFR5cGVFcnJvcik6CiAgICAgICAgICAgICAgICBza2lwcGVkLmFwcGVuZCgib3ZlcnJpZGUgIiArIGFyY2gpCiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBpZiBtZXJnZWRfb3ZlcnJpZGVzLmdldChhcmNoKSAhPSBwOgogICAgICAgICAgICAgICAgbWVyZ2VkX292ZXJyaWRlc1thcmNoXSA9IHAKICAgICAgICAgICAgICAgIHByZXNldF9jb3VudCArPSAxCiAgICAgICAgbmFtZXMgPSB7bWVyZ2VkX292ZXJyaWRlcy5nZXQoYSwgdilbIm5hbWUiXSBmb3IgYSwgdiBpbiBidWlsdC5pdGVtcygpfQogICAgICAgIGZvciBwIGluIHNvdXJjZV91c2VyczoKICAgICAgICAgICAgdHJ5OgogICAgICAgICAgICAgICAgY2hlY2tfcHJlc2V0KHApCiAgICAgICAgICAgICAgICBpZiBwWyJhcmNoIl0gbm90IGluIGJ1aWx0IG9yIHBbIm5hbWUiXSBpbiBuYW1lczoKICAgICAgICAgICAgICAgICAgICByYWlzZSBWYWx1ZUVycm9yKCJVbmF2YWlsYWJsZSBhcmNoaXRlY3R1cmUgb3IgbmFtZSBjb25mbGljdCIpCiAgICAgICAgICAgIGV4Y2VwdCAoVmFsdWVFcnJvciwgS2V5RXJyb3IsIFR5cGVFcnJvcik6CiAgICAgICAgICAgICAgICBza2lwcGVkLmFwcGVuZCgidXNlciBwcmVzZXQiKQogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgbWF0Y2hlcyA9IFtpIGZvciBpLCB2IGluIGVudW1lcmF0ZShtZXJnZWRfdXNlcnMpIGlmIHZbIm5hbWUiXSA9PSBwWyJuYW1lIl1dCiAgICAgICAgICAgIGlmIG1hdGNoZXM6CiAgICAgICAgICAgICAgICBpZiBtZXJnZWRfdXNlcnNbbWF0Y2hlc1swXV0gIT0gcDoKICAgICAgICAgICAgICAgICAgICBtZXJnZWRfdXNlcnNbbWF0Y2hlc1swXV0gPSBwCiAgICAgICAgICAgICAgICAgICAgcHJlc2V0X2NvdW50ICs9IDEKICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIG1lcmdlZF91c2Vycy5hcHBlbmQocCkKICAgICAgICAgICAgICAgIHByZXNldF9jb3VudCArPSAxCiAgICAgICAgaWYgbWVyZ2VkX292ZXJyaWRlcyAhPSBkZXN0X292ZXJyaWRlczoKICAgICAgICAgICAgd3JpdGVzW29wXSA9IHNlcmlhbGl6ZShtZXJnZWRfb3ZlcnJpZGVzKQogICAgICAgIGlmIG1lcmdlZF91c2VycyAhPSBkZXN0X3VzZXJzOgogICAgICAgICAgICB3cml0ZXNbdXBdID0gc2VyaWFsaXplKG1lcmdlZF91c2VycykKICAgICAgICBuYW1lcy51cGRhdGUocFsibmFtZSJdIGZvciBwIGluIG1lcmdlZF91c2VycykKICAgICAgICAjIE1vZGVsIG5hbWVzIGFyZSBzZXR0aW5ncywgbm90IG1vZGVsIGZpbGVzLiBLZWVwIG9ubHkgcmVjb3JkcyBmb3IgYXZhaWxhYmxlIHByZXNldHMuCiAgICAgICAgcmVjb3JkcyA9IGNmZy5nZXQoImZvcmdlX3ByZXNldF9tb2RlbHMiLCB7fSkKICAgICAgICBzcmNfcmVjb3JkcyA9IGNvbnZlcnRlZC5nZXQoImZvcmdlX3ByZXNldF9tb2RlbHMiLCB7fSkKICAgICAgICBpZiBpc2luc3RhbmNlKHJlY29yZHMsIGRpY3QpIGFuZCBpc2luc3RhbmNlKHNyY19yZWNvcmRzLCBkaWN0KToKICAgICAgICAgICAgZm9yIG5hbWUsIHJlYyBpbiBzcmNfcmVjb3Jkcy5pdGVtcygpOgogICAgICAgICAgICAgICAgaWYgbmFtZSBpbiBuYW1lcyBhbmQgaXNpbnN0YW5jZShyZWMsIGRpY3QpIGFuZCBzZXQocmVjKSA8PSBzZXQoTU9ERUxfRklFTERTKSBhbmQgYWxsKG1vZGVsX3ZhbHVlX29rKGssIHYpIGZvciBrLCB2IGluIHJlYy5pdGVtcygpKToKICAgICAgICAgICAgICAgICAgICByZWNvcmRzW25hbWVdID0gcmVjCiAgICAgICAgICAgIGlmIHJlY29yZHMgb3IgImZvcmdlX3ByZXNldF9tb2RlbHMiIGluIGNmZzoKICAgICAgICAgICAgICAgIGNmZ1siZm9yZ2VfcHJlc2V0X21vZGVscyJdID0gcmVjb3JkcwogICAgICAgIHNlbGVjdGVkID0gY29udmVydGVkLmdldCgiZm9yZ2VfcHJlc2V0IikKICAgICAgICBpZiBpc2luc3RhbmNlKHNlbGVjdGVkLCBzdHIpIGFuZCBzZWxlY3RlZCBpbiBuYW1lczoKICAgICAgICAgICAgY2ZnWyJmb3JnZV9wcmVzZXQiXSA9IHNlbGVjdGVkCiAgICBlbGlmIHRhcmdldF91aWQgPT0gU09VUkNFIGFuZCBzb3VyY2VfdWlkID09IFRBUkdFVDoKICAgICAgICBjb252ZXJ0ZWQsIHJldmVyc2VfbWVzc2FnZXMsIHJldmVyc2Vfd2FybmluZ3MgPSByZXZlcnNlX3ByZXNldHMoaW5jb21pbmcsIHJvb3QsIHNvdXJjZSkKICAgICAgICBhcmNoZXMgPSBvbGRfYXJjaGVzKHJvb3QpCiAgICAgICAgZm9yIGtleSwgdmFsdWUgaW4gY29udmVydGVkLml0ZW1zKCk6CiAgICAgICAgICAgIGlmIGxlZ2FjeV9rZXkoa2V5LCBhcmNoZXMpIGFuZCBjZmcuZ2V0KGtleSwgb2JqZWN0KCkpICE9IHZhbHVlOgogICAgICAgICAgICAgICAgY2ZnW2tleV0gPSB2YWx1ZQogICAgICAgICAgICAgICAgcHJlc2V0X2NvdW50ICs9IDEKICAgICAgICBjZmdbImZvcmdlX3ByZXNldCJdID0gY29udmVydGVkWyJmb3JnZV9wcmVzZXQiXQogICAgICAgIGZvciBmaWVsZCwga2V5IGluIEdMT0JBTFMuaXRlbXMoKToKICAgICAgICAgICAgaWYga2V5IGluIGNvbnZlcnRlZDoKICAgICAgICAgICAgICAgIGNmZ1trZXldID0gY29udmVydGVkW2tleV0KICAgICAgICAgICAgZWxzZToKICAgICAgICAgICAgICAgIGNmZy5wb3Aoa2V5LCBOb25lKQogICAgICAgIGZvciBtc2cgaW4gcmV2ZXJzZV9tZXNzYWdlczoKICAgICAgICAgICAgcHJpbnQoIkNIQU5HRToiLCBtc2cpCiAgICAgICAgZm9yIG1zZyBpbiByZXZlcnNlX3dhcm5pbmdzOgogICAgICAgICAgICBwcmludCgiV0FSTklORzoiLCBtc2cpCiAgICBlbGlmIHRhcmdldF91aWQgPT0gU09VUkNFIGFuZCBzb3VyY2VfdWlkID09IFNPVVJDRToKICAgICAgICBhcmNoZXMgPSBvbGRfYXJjaGVzKHJvb3QpICYgb2xkX2FyY2hlcyhzb3VyY2UpCiAgICAgICAgZm9yIGtleSwgdmFsdWUgaW4gaW5jb21pbmcuaXRlbXMoKToKICAgICAgICAgICAgaWYgbGVnYWN5X2tleShrZXksIGFyY2hlcykgYW5kIGNmZy5nZXQoa2V5LCBvYmplY3QoKSkgIT0gdmFsdWU6CiAgICAgICAgICAgICAgICBjZmdba2V5XSA9IHZhbHVlCiAgICAgICAgICAgICAgICBwcmVzZXRfY291bnQgKz0gMQogICAgICAgIHNlbGVjdGVkID0gaW5jb21pbmcuZ2V0KCJmb3JnZV9wcmVzZXQiKQogICAgICAgIGlmIGlzaW5zdGFuY2Uoc2VsZWN0ZWQsIHN0cikgYW5kIHNlbGVjdGVkLmxvd2VyKCkgaW4gYXJjaGVzOgogICAgICAgICAgICBjZmdbImZvcmdlX3ByZXNldCJdID0gc2VsZWN0ZWQKICAgIGVsaWYgc291cmNlX3VpZCAhPSB0YXJnZXRfdWlkOgogICAgICAgIHByaW50KCJXQVJOSU5HOiBwcmVzZXQgZm9ybWF0cyBkaWZmZXI7IG9ubHkgY29tcGF0aWJsZSBjb3JlIHNldHRpbmdzIGltcG9ydGVkLiIpCiAgICAjIENvcHkgb25seSB1bmFtYmlndW91cyBjb3JlIFVJIGVudHJpZXMsIG5vdCBleHRlbnNpb24gZW50cmllcyBzdG9yZWQgaW4gdWktY29uZmlnLmpzb24uCiAgICB1aV9jb3VudCA9IDAKICAgIHNvdXJjZV91aSwgZGVzdF91aSA9IHNvdXJjZSAvICJ1aS1jb25maWcuanNvbiIsIHJvb3QgLyAidWktY29uZmlnLmpzb24iCiAgICBpZiBzb3VyY2VfdWkuaXNfZmlsZSgpOgogICAgICAgIG9sZF91aSA9IGpzb24ubG9hZHMod3JpdGVzW2Rlc3RfdWldKSBpZiBkZXN0X3VpIGluIHdyaXRlcyBlbHNlIG9iamVjdF9qc29uKGRlc3RfdWksIHt9LCBUcnVlKQogICAgICAgIG5ld191aSA9IGNvcHkuZGVlcGNvcHkob2xkX3VpKQogICAgICAgIGZvciBrZXksIHZhbCBpbiBvYmplY3RfanNvbihzb3VyY2VfdWkpLml0ZW1zKCk6CiAgICAgICAgICAgIGlmIG5vdCBjb3JlX3VpX2tleShrZXkpOgogICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgaWYga2V5IGluIG9sZF91aSBhbmQgdHlwZShvbGRfdWlba2V5XSkgaXMgbm90IHR5cGUodmFsKSBhbmQgbm90ICgKICAgICAgICAgICAgICAgICAgICB0eXBlKG9sZF91aVtrZXldKSBpbiAoaW50LCBmbG9hdCkgYW5kIHR5cGUodmFsKSBpbiAoaW50LCBmbG9hdCkpOgogICAgICAgICAgICAgICAgc2tpcHBlZC5hcHBlbmQoIlVJICIgKyBrZXkpCiAgICAgICAgICAgICAgICBjb250aW51ZQogICAgICAgICAgICBpZiBrZXkuZW5kc3dpdGgoIi92YWx1ZSIpIGFuZCB0eXBlKHZhbCkgaW4gKGludCwgZmxvYXQpOgogICAgICAgICAgICAgICAgcHJlZml4ID0ga2V5WzotbGVuKCJ2YWx1ZSIpXQogICAgICAgICAgICAgICAgbG93LCBoaWdoID0gb2xkX3VpLmdldChwcmVmaXggKyAibWluaW11bSIpLCBvbGRfdWkuZ2V0KHByZWZpeCArICJtYXhpbXVtIikKICAgICAgICAgICAgICAgIGlmICh0eXBlKGxvdykgaW4gKGludCwgZmxvYXQpIGFuZCB2YWwgPCBsb3cpIG9yICh0eXBlKGhpZ2gpIGluIChpbnQsIGZsb2F0KSBhbmQgdmFsID4gaGlnaCk6CiAgICAgICAgICAgICAgICAgICAgc2tpcHBlZC5hcHBlbmQoIlVJICIgKyBrZXkpCiAgICAgICAgICAgICAgICAgICAgY29udGludWUKICAgICAgICAgICAgaWYgbmV3X3VpLmdldChrZXksIG9iamVjdCgpKSAhPSB2YWw6CiAgICAgICAgICAgICAgICBuZXdfdWlba2V5XSA9IHZhbAogICAgICAgICAgICAgICAgdWlfY291bnQgKz0gMQogICAgICAgIGlmIG5ld191aSAhPSBvbGRfdWk6CiAgICAgICAgICAgIHdyaXRlc1tkZXN0X3VpXSA9IHNlcmlhbGl6ZShuZXdfdWkpCiAgICBkaXJzLCBjaGFuZ2VzLCB3YXJuaW5ncyA9IHBhdGhfcGxhbihyb290LCBjZmcsIHRhcmdldF9zcGVjLCBvdXRwdXRfbmFtZSkKICAgIGlmIGNmZyAhPSBjZmdfb3JpZ2luYWw6CiAgICAgICAgd3JpdGVzW2NvbmZpZ19wYXRoXSA9IHNlcmlhbGl6ZShjZmcpCiAgICBlbHNlOgogICAgICAgIHdyaXRlcy5wb3AoY29uZmlnX3BhdGgsIE5vbmUpCiAgICAjIFdyaXRlIGNvbmZpZyBsYXN0IChhZnRlciBwcmVzZXRzIGFuZCBVSSkuIERvIG5vdCBhbHRlciBzb3VyY2UgZmlsZXMuCiAgICBvcmRlcmVkID0gWyhwLCB2KSBmb3IgcCwgdiBpbiB3cml0ZXMuaXRlbXMoKSBpZiBwICE9IGNvbmZpZ19wYXRoXQogICAgaWYgY29uZmlnX3BhdGggaW4gd3JpdGVzOgogICAgICAgIG9yZGVyZWQuYXBwZW5kKChjb25maWdfcGF0aCwgd3JpdGVzW2NvbmZpZ19wYXRoXSkpCiAgICBwcmludCgiU291cmNlOiIsIHNvdXJjZSkKICAgIHByaW50KCJDSEFOR0U6IENvcmUgb3B0aW9ucyBpbXBvcnRlZDoiLCBzb3VyY2VfY291bnQpCiAgICBwcmludCgiQ0hBTkdFOiBQcmVzZXQgZW50cmllcyBpbXBvcnRlZDoiLCBwcmVzZXRfY291bnQpCiAgICBwcmludCgiQ0hBTkdFOiBDb3JlIFVJIGVudHJpZXMgaW1wb3J0ZWQ6IiwgdWlfY291bnQpCiAgICBmb3IgbXNnIGluIGNoYW5nZXM6CiAgICAgICAgcHJpbnQoIkNIQU5HRToiLCBtc2cpCiAgICBmb3Iga2V5IGluIHNraXBwZWQ6CiAgICAgICAgcHJpbnQoIldBUk5JTkc6IEluY29tcGF0aWJsZSBvciB1bmF2YWlsYWJsZSBzb3VyY2Ugc2V0dGluZyBza2lwcGVkOiIsIGtleSkKICAgIGZvciBtc2cgaW4gd2FybmluZ3M6CiAgICAgICAgcHJpbnQoIldBUk5JTkc6IiwgbXNnKQogICAgZm9yIHBhdGggaW4gZGlyczoKICAgICAgICBwcmludCgiQ1JFQVRFIERJUkVDVE9SWToiLCBwYXRoKQogICAgZm9yIHBhdGgsIF8gaW4gb3JkZXJlZDoKICAgICAgICBwcmludCgiVVBEQVRFIEZJTEU6IiwgcGF0aC5yZWxhdGl2ZV90byhyb290KSkKICAgIHByaW50KCJFeHRlbnNpb24gb3B0aW9ucyBpbiBkZXN0aW5hdGlvbiBrZXB0LiBObyBleHRlbnNpb24gZmlsZXMsIG1vZGVscywgbGF1bmNoZXIgb3IgcGFja2FnZXMgdHJhbnNmZXJyZWQuIikKICAgIHJldHVybiBvcmRlcmVkLCBkaXJzLCB3YXJuaW5ncwoKCmRlZiBtaWdyYXRlKHJvb3QsIGFwcGx5PUZhbHNlLCBzb3VyY2U9Tm9uZSwgc3luY191aT1GYWxzZSwgdWlfb25seT1GYWxzZSwgdWlfc2VsZWN0aW9uPU5vbmUpOgogICAgaWYgdWlfb25seToKICAgICAgICBpZiBzb3VyY2U6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIlVJLW9ubHkgbW9kZSBjYW5ub3QgaW1wb3J0IGFub3RoZXIgaW5zdGFsbGF0aW9uIikKICAgICAgICB3cml0ZXMsIGRpcnMsIHdhcm5pbmdzID0gcGxhbl91aV9ib3VuZHMocm9vdCwgdWlfc2VsZWN0aW9uKQogICAgZWxpZiBzb3VyY2U6CiAgICAgICAgd3JpdGVzLCBkaXJzLCB3YXJuaW5ncyA9IHByZXBhcmVfdHJhbnNmZXIocm9vdCwgc291cmNlLCBzeW5jX3VpPXN5bmNfdWksIHVpX3NlbGVjdGlvbj11aV9zZWxlY3Rpb24pCiAgICBlbHNlOgogICAgICAgIHdyaXRlcywgZGlycywgd2FybmluZ3MgPSBwcmVwYXJlKHJvb3QsIHN5bmNfdWk9c3luY191aSwgdWlfc2VsZWN0aW9uPXVpX3NlbGVjdGlvbikKICAgIGlmIG5vdCBhcHBseToKICAgICAgICByZXR1cm4gIlNIQURBUl9NSUdSQVRJT05fUExBTiIgaWYgd3JpdGVzIG9yIGRpcnMgZWxzZSAiU0hBREFSX01JR1JBVElPTl9TS0lQIgogICAgc3RhZ2VkID0gW10KICAgIHRyeToKICAgICAgICBmb3IgcGF0aCwgZGF0YSBpbiB3cml0ZXM6CiAgICAgICAgICAgIHJlcXVpcmVfcGxhaW4ocGF0aCkKICAgICAgICAgICAgZmQsIHRlbXAgPSB0ZW1wZmlsZS5ta3N0ZW1wKHByZWZpeD0iLnNoYWRhci1taWdyYXRlLSIsIHN1ZmZpeD0iLnRtcCIsIGRpcj1wYXRoLnBhcmVudCkKICAgICAgICAgICAgc3RhZ2VkLmFwcGVuZCgocGF0aCwgUGF0aCh0ZW1wKSkpCiAgICAgICAgICAgIHdpdGggb3MuZmRvcGVuKGZkLCAid2IiKSBhcyBzdHJlYW06CiAgICAgICAgICAgICAgICBzdHJlYW0ud3JpdGUoZGF0YSkKICAgICAgICAgICAgICAgIHN0cmVhbS5mbHVzaCgpCiAgICAgICAgICAgICAgICBvcy5mc3luYyhzdHJlYW0uZmlsZW5vKCkpCiAgICAgICAgZm9yIHBhdGggaW4gZGlyczoKICAgICAgICAgICAgcmVxdWlyZV9wbGFpbihwYXRoKQogICAgICAgICAgICBwYXRoLm1rZGlyKHBhcmVudHM9VHJ1ZSwgZXhpc3Rfb2s9VHJ1ZSkKICAgICAgICBmb3IgcGF0aCwgdGVtcCBpbiBzdGFnZWQ6CiAgICAgICAgICAgIG9zLnJlcGxhY2UodGVtcCwgcGF0aCkKICAgIGZpbmFsbHk6CiAgICAgICAgZm9yIF8sIHRlbXAgaW4gc3RhZ2VkOgogICAgICAgICAgICB0ZW1wLnVubGluayhtaXNzaW5nX29rPVRydWUpCiAgICByZXR1cm4gIlNIQURBUl9NSUdSQVRJT05fT0siIGlmIHdyaXRlcyBvciBkaXJzIGVsc2UgIlNIQURBUl9NSUdSQVRJT05fU0tJUCIKCmlmIF9fbmFtZV9fID09ICJfX21haW5fXyI6CiAgICBmb3Igc3RyZWFtIGluIChzeXMuc3Rkb3V0LCBzeXMuc3RkZXJyKToKICAgICAgICBpZiBoYXNhdHRyKHN0cmVhbSwgInJlY29uZmlndXJlIik6CiAgICAgICAgICAgIHN0cmVhbS5yZWNvbmZpZ3VyZShlbmNvZGluZz0idXRmLTgiLCBlcnJvcnM9ImJhY2tzbGFzaHJlcGxhY2UiKQogICAgdHJ5OgogICAgICAgIGlmIGxlbihzeXMuYXJndikgPCAzIG9yIHN5cy5hcmd2WzJdIG5vdCBpbiAoIi0tcGxhbiIsICItLWFwcGx5Iik6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkV4cGVjdGVkIHJvb3QgYW5kIC0tcGxhbiBvciAtLWFwcGx5IikKICAgICAgICBhcmdzID0gc3lzLmFyZ3ZbMzpdCiAgICAgICAgdWlfc2VsZWN0aW9uID0gTm9uZQogICAgICAgIGlmICItLXVpLXNlbGVjdCIgaW4gYXJnczoKICAgICAgICAgICAgaSA9IGFyZ3MuaW5kZXgoIi0tdWktc2VsZWN0IikKICAgICAgICAgICAgaWYgaSArIDEgPj0gbGVuKGFyZ3MpOgogICAgICAgICAgICAgICAgcmFpc2UgVmFsdWVFcnJvcigiTWlzc2luZyBzZWxlY3RlZCBVSSBzbGlkZXIgbGlzdCIpCiAgICAgICAgICAgIGl0ZW1zID0ganNvbi5sb2FkcyhhcmdzW2kgKyAxXSkKICAgICAgICAgICAgaWYgbm90IGlzaW5zdGFuY2UoaXRlbXMsIGxpc3QpIG9yIG5vdCBhbGwoaXNpbnN0YW5jZSh4LCBzdHIpIGZvciB4IGluIGl0ZW1zKToKICAgICAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgc2VsZWN0ZWQgVUkgc2xpZGVyIGxpc3QiKQogICAgICAgICAgICB1aV9zZWxlY3Rpb24gPSBzZXQoaXRlbXMpCiAgICAgICAgICAgIGRlbCBhcmdzW2k6aSsyXQogICAgICAgIHN5bmNfdWksIHVpX29ubHkgPSAiLS11aS1ib3VuZHMiIGluIGFyZ3MsICItLXVpLW9ubHkiIGluIGFyZ3MKICAgICAgICBhcmdzID0gW2EgZm9yIGEgaW4gYXJncyBpZiBhIG5vdCBpbiAoIi0tdWktYm91bmRzIiwgIi0tdWktb25seSIpXQogICAgICAgIGlmIGxlbihhcmdzKSA+IDEgb3IgYW55KGEuc3RhcnRzd2l0aCgiLS0iKSBmb3IgYSBpbiBhcmdzKSBvciAoc3luY191aSBhbmQgdWlfb25seSk6CiAgICAgICAgICAgIHJhaXNlIFZhbHVlRXJyb3IoIkludmFsaWQgbWlncmF0aW9uIGFyZ3VtZW50cyIpCiAgICAgICAgcHJpbnQobWlncmF0ZShzeXMuYXJndlsxXSwgYXBwbHk9c3lzLmFyZ3ZbMl0gPT0gIi0tYXBwbHkiLAogICAgICAgICAgICAgICAgICAgICAgc291cmNlPWFyZ3NbMF0gaWYgYXJncyBlbHNlIE5vbmUsIHN5bmNfdWk9c3luY191aSwgdWlfb25seT11aV9vbmx5LCB1aV9zZWxlY3Rpb249dWlfc2VsZWN0aW9uKSkKICAgIGV4Y2VwdCBFeGNlcHRpb24gYXMgZXhjOgogICAgICAgIHByaW50KGYiTWlncmF0aW9uIGVycm9yOiB7ZXhjfSIsIGZpbGU9c3lzLnN0ZGVycikKICAgICAgICBzeXMuZXhpdCgxKQo='
$code=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($source64))
$tmp=[IO.Path]::GetTempFileName()
try{
[IO.File]::WriteAllText($tmp,$code,$utf8)
$preview=Run-External $active.Python (@('-I','-S',$tmp,$r,'--plan')+$sourceArgs+$uiArgs) $r -Quiet
foreach($line in $preview.Out){Log $line}
if($uiArgs.Count){
$groups=[ordered]@{}
foreach($line in $preview.Out){
if($line -match '^CHANGE: UI (.+)/(minimum|maximum|step): (.+)$'){
$key=$Matches[1];$detail=$Matches[2]+': '+$Matches[3]
if(-not $groups.Contains($key)){$groups[$key]=@()}
$groups[$key]+=$detail
}}
if($groups.Count){
$items=@(foreach($key in $groups.Keys){[pscustomobject]@{Relative=($key+'    '+($groups[$key] -join '; '));Prefix=$key}})
$selection=Choose-TransferFiles $items '' '' 'Ограничения интерфейса Forge' 'Отметьте ползунки, для которых нужно применить новые заводские ограничения. Снимите отметки, если хотите сохранить собственные диапазоны. Значения и видимость не сбрасываются.'
if(-not $selection.Accepted){return}
$keys=@(foreach($item in $selection.Items){[string]$item.Prefix})
if($uiOnly -and -not $keys.Count){return}
$uiArgs+=@('--ui-select',(ConvertTo-Json -InputObject @($keys) -Compress))
$preview=Run-External $active.Python (@('-I','-S',$tmp,$r,'--plan')+$sourceArgs+$uiArgs) $r -Quiet
foreach($line in $preview.Out){Log $line}
}}
if($preview.Out -contains 'SHADAR_MIGRATION_SKIP'){$script:skip++;return}
if($preview.Out -notcontains 'SHADAR_MIGRATION_PLAN'){throw 'Нет подтверждения плана миграции.'}
$details=@($preview.Out | Where-Object {$_ -match '^(CHANGE|CREATE DIRECTORY|UPDATE FILE|WARNING):'})
$summary=($details | Select-Object -First 12) -join "`n"
if($details.Count -gt 12){$summary+="`nОстальные изменения и предупреждения см. в журнале."}
$question=if($uiOnly){"Полностью закройте выбранный Forge.`nОбновить только служебные границы и шаг ползунков в ui-config.json?`nconfig.json, значения, видимость и пресеты останутся нетронутыми. Проверьте план, если меняли диапазоны вручную.`n$summary`nАвтоматический архив не создаётся."}elseif($sourceArgs.Count){"Полностью закройте обе сборки.`nПеренести настройки из $src в $r?`nПоддерживаемые настройки источника заменят соответствующие настройки назначения. Расширения не меняются.`n$summary`nАвтоматический архив не создаётся."}else{"Полностью закройте выбранный Forge.`nПрименить адаптацию к $r?`n$summary`nАвтоматический архив не создаётся."}
if(-not (Ask $question)){return}
Check-Cancel
$result=Run-External $active.Python (@('-I','-S',$tmp,$r,'--apply')+$sourceArgs+$uiArgs) $r -Quiet
foreach($line in $result.Out){Log $line}
if($result.Out -contains 'SHADAR_MIGRATION_OK'){$script:ok++}
elseif($result.Out -contains 'SHADAR_MIGRATION_SKIP'){$script:skip++}
else{throw 'Нет подтверждения миграции.'}
}finally{[IO.File]::Delete($tmp)}
}

function Show-MaintPage([string]$preferred=''){
foreach($p in @($rootBox.Text,$forgePath.Text)){if($p){Add-Detected $p}}
Refresh-Maintenance $preferred;Set-Page 'maintenance'
}
function Change-MaintRevision($entry){
$r=Get-ModelRoot $entry;if($entry.Kind -notin @('ComfyUI','Forge Neo','Forge Classic','Forge original','Forge Neo (torch)')){throw 'Сначала необходимо определить тип Forge.'}
$git=Find-Exe 'git';Assert-GitRoot $git $r
$choice=Select-CoreRevision $git $r $entry.Kind;if(-not $choice){return}
if(-not (Ask "Закройте сборку. Переключить $r на $($choice.Label)?`nЯдро изменится, зависимости и модели останутся. Для старого ядра может потребоваться отдельное venv.")){return}
Switch-CoreRevision $git $r $entry.Kind $choice;$script:ok++
}
function Open-MaintConsole($entry,$e){
$r=Get-ModelRoot $entry
# The paths are taken from verified local environments. CMD /K receives a quoted activate.bat path.
if($e.Portable){throw 'Для portable Python нет activate.bat. Используйте кнопку проверки или откройте папку.'}
$activate=Join-Path $e.Path 'Scripts\activate.bat';if(-not [IO.File]::Exists($activate)){throw 'activate.bat не найден.'}
if($activate -match '[%&!^|<>"\r\n]'){throw 'Путь содержит символы, небезопасные для CMD.'}
[void](Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\cmd.exe') -ArgumentList ('/d /k ""'+$activate+'""') -WorkingDirectory $r);$script:ok++
}
function Remove-MaintEnvironment($entry,$e){
$r=Get-ModelRoot $entry;$active=Get-ActiveEnvironment $r ($entry.Kind -eq 'ComfyUI')
if($active -and $active.Python -ieq $e.Python){throw 'Нельзя удалять активное окружение. Сначала переключите сборку.'}
if($e.Portable -or $e.Name -notmatch '^(?:venv|\.venv|venv-[A-Za-z0-9][A-Za-z0-9_-]{0,62})$' -or (Split-Path -Parent $e.Path) -ine $r){throw 'Удаление разрешено только для неактивных локальных venv, .venv и venv-*. Portable защищён.'}
if(-not (Ask "Безвозвратно удалить неактивное окружение $($e.Path)?`nЭто может освободить несколько ГБ. Закройте все экземпляры Python, использующие его.")){return}
Assert-PlainPath $e.Path
if(-not [IO.File]::Exists((Join-Path $e.Path 'pyvenv.cfg'))){throw 'Не найден pyvenv.cfg. Удаление отменено.'}
# Reject nested junctions/symlinks before recursive removal. Never traverse them.
$q=New-Object 'System.Collections.Generic.Queue[string]';$q.Enqueue($e.Path)
while($q.Count){Check-Cancel;[Windows.Forms.Application]::DoEvents();$d=$q.Dequeue();foreach($f in @(Get-ChildItem -LiteralPath $d -Force)){if($f.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Внутри обнаружена ссылка; удаление отменено: $($f.FullName)"};if($f.PSIsContainer){$q.Enqueue($f.FullName)}}}
Check-Cancel;Remove-Item -LiteralPath $e.Path -Recurse -Force -ErrorAction Stop;Log "Удалено: $($e.Path)";$script:ok++
}


$navMaint.Add_Click({try{Show-MaintPage}catch{Log $_.Exception.Message}})
$libManage.Add_Click({try{Show-MaintPage (Selected-Install).Path}catch{Log $_.Exception.Message}})
$maintRefresh.Add_Click({Refresh-Maintenance})
$maintBuild.Add_SelectedIndexChanged({Refresh-MaintDetails})
$maintVersion.Add_Click({Run-Operation 'Выбор версии ядра' {Change-MaintRevision (Get-MaintEntry);Refresh-MaintDetails} $false})
$maintRollback.Add_Click({Run-Operation 'Откат ядра' {$e=Get-MaintEntry;Restore-CoreVersion (Get-ModelRoot $e) $e.Kind;Refresh-MaintDetails} $false})
$maintPoint.Add_Click({Run-Operation 'Точка отката' {$e=Get-MaintEntry;Save-VersionPoint (Find-Exe 'git') (Get-ModelRoot $e) 'Ручная точка';$script:ok++;Refresh-MaintDetails} $false})
$maintCreate.Add_Click({Run-Operation 'Создание окружения' {New-MaintEnvironment (Get-MaintEntry);Refresh-MaintDetails} $false})
$maintRecreate.Add_Click({Run-Operation 'Пересоздание окружения' {try{New-MaintEnvironment (Get-MaintEntry) $true (Selected-MaintEnvironment)}finally{Refresh-MaintDetails}} $false})
$maintTorch.Add_Click({Run-Operation 'Смена PyTorch в выбранном venv' {Change-MaintTorch (Get-MaintEntry) (Selected-MaintEnvironment)} $false})
$maintActivate.Add_Click({Run-Operation 'Переключение окружения' {$e=Get-MaintEntry;$envInfo=Selected-MaintEnvironment;if(Ask "Закройте сборку. Выбрать $($envInfo.Python)? BAT и операции обслуживания будут использовать это окружение."){Set-ActiveEnvironment (Get-ModelRoot $e) ($e.Kind -eq 'ComfyUI') $envInfo;$script:ok++;Refresh-MaintDetails}} $false})
$maintRemove.Add_Click({Run-Operation 'Удаление окружения' {Remove-MaintEnvironment (Get-MaintEntry) (Selected-MaintEnvironment);Refresh-MaintDetails} $false})
$maintCheck.Add_Click({Run-Operation 'Проверка окружения' {$e=Get-MaintEntry;$r=Get-ModelRoot $e;$envInfo=Selected-MaintEnvironment;Inspect-Env $r $envInfo.Python;[void](Run-External (Find-Exe 'uv') @('--no-config','pip','check','--python',$envInfo.Python) $r);$script:ok++} $false})
$maintExport.Add_Click({Run-Operation 'Экспорт пакетов' {Save-MaintPackages (Get-MaintEntry) (Selected-MaintEnvironment)} $false})
$maintCmd.Add_Click({Run-Operation 'CMD окружения' {Open-MaintConsole (Get-MaintEntry) (Selected-MaintEnvironment)} $false})
$maintEnvFolder.Add_Click({Run-Operation 'Папка окружения' {$envInfo=Selected-MaintEnvironment;[void](Start-Process explorer.exe -ArgumentList (Quote-Arg $envInfo.Path));$script:ok++} $false})
$maintBackup.Add_Click({Run-Operation 'Архив настроек' {Save-SettingsDialog (Get-MaintEntry)} $false})
$maintRestore.Add_Click({Run-Operation 'Восстановление настроек' {Open-SettingsDialog (Get-MaintEntry);Refresh-MaintDetails} $false})
$maintTransfer.Add_Click({Run-Operation 'Перенос расширений и нод' {Transfer-MaintSettings (Get-MaintEntry);Refresh-MaintDetails} $false})
$maintMigrate.Add_Click({Run-Operation 'Миграция настроек Forge' {Convert-MaintForgeSettings (Get-MaintEntry)} $false})

$navLibrary.Add_Click({Refresh-Library;Set-Page 'library'})
$libScan.Add_Click({Run-Operation 'Поиск установленных сборок' {Find-Roots} $false})
$forgeScan.Add_Click({Run-Operation 'Поиск установленных сборок' {Find-Roots} $false})
$libAdd.Add_Click({Run-Operation 'Добавление сборки' {$p=Select-Folder 'Выберите папку ComfyUI или Forge';if($p){if(-not (Resolve-Root $p) -and -not (Resolve-Forge $p)){throw 'Не найдена поддерживаемая сборка.'};Add-Detected $p;Refresh-Library;$script:ok++}} $false})
$libForget.Add_Click({Run-Operation 'Удаление записи' {$e=Selected-Install;if(Ask "Убрать из списка $($e.Path)? Файлы останутся на диске."){$box=if($e.Kind -eq 'ComfyUI'){$rootBox}else{$forgePath};$box.Items.Remove($e.Path);if($box.Text -eq $e.Path){$box.Text=''};$script:registry.Remove([string]$e.Path);Save-Library;Refresh-Library;$script:ok++}} $false})
$libFolder.Add_Click({Run-Operation 'Открытие папки' {$e=Selected-Install;if(-not (Test-Path -LiteralPath $e.Path -PathType Container)){throw 'Папка недоступна.'};[void](Start-Process explorer.exe -ArgumentList (Quote-Arg $e.Path));$script:ok++} $false})
$libService.Add_Click({Run-Operation 'Выбор сборки' {Select-Install (Selected-Install);$script:ok++} $false})
$libList.Add_DoubleClick({Run-Operation 'Выбор сборки' {Select-Install (Selected-Install);$script:ok++} $false})
$comfyArgEdit.Add_Click({Run-Operation 'Аргументы ComfyUI' {$r=Get-Root;$py=Get-Python $r;Show-ArgumentEditor $r $py $true} $false})
$forgeArgEdit.Add_Click({Run-Operation 'Аргументы Forge' {$r=Forge-Root;$py=Forge-Python $r;Show-ArgumentEditor $r $py $false} $false})
$libLaunch.Add_Click({Run-Operation 'Запуск сборки' {$e=Selected-Install;Select-Install $e;if($e.Kind -eq 'ComfyUI'){if(Open-ComfyLauncher (Get-Root)){$script:ok++}else{$script:skip++}}else{Open-ForgeLauncher (Forge-Root);$script:ok++}} $false})
$libLink.Add_Click({Run-Operation 'Создание ссылок внутри папки моделей' {Link-Models (Selected-Install)} $false})
$libImport.Add_Click({Run-Operation 'Импорт ссылок из другой сборки' {Import-ModelLinks (Selected-Install)} $false})
$sysLse.Add_Click({Run-Operation 'Установка Link Shell Extension' {Install-LinkShell;Show-System} $false})
$sysCache.Add_Click({Run-Operation 'Очистка кэша' {Show-CacheCleanup} $false})
$forgeResume.Add_Click({Run-Operation 'Продолжение установки Forge' {Resume-Forge}})
$forgeEditShaDar.Add_CheckedChanged({Save-ForgeLauncherChoice 'EditShaDar' $forgeEditShaDar.Checked})
$forgeRunShaDar.Add_CheckedChanged({Save-ForgeLauncherChoice 'RunShaDar' $forgeRunShaDar.Checked})
$forgePath.Add_SelectedIndexChanged({if(-not $script:busy -and (Resolve-Forge $forgePath.Text)){Set-ForgeDetected (Resolve-Forge $forgePath.Text)}})
$forgePath.Add_Leave({if(-not $script:busy -and (Resolve-Forge $forgePath.Text)){Set-ForgeDetected (Resolve-Forge $forgePath.Text)}})

$navComfy.Add_Click({Set-Page 'comfy'})
$navForge.Add_Click({Set-Page 'forge'})
$navSystem.Add_Click({Set-Page 'system';Run-Operation 'Проверка системы' {Show-System} $false})
$sysCheck.Add_Click({Run-Operation 'Проверка системы' {Show-System} $false})
$sysBasic.Add_Click({Run-Operation 'Подготовка системы' {if(Ensure-Basics){$script:ok++;Show-System}}})
$sysCompiler.Add_Click({Run-Operation 'Установка Build Tools' {Install-Compiler;Show-System}})
$sysCuda.Add_Click({Run-Operation 'Установка CUDA Toolkit' {Install-CudaToolkit;Show-System}})
$sysDriver.Add_Click({Open-Official 'https://www.nvidia.com/Download/index.aspx'})
$sysLinks.Add_Click({
$d=New-Object Windows.Forms.Form;$d.Text='Официальные источники';$d.StartPosition='CenterParent';$d.ClientSize=New-Object Drawing.Size(530,305);$d.BackColor=$bg;$d.ForeColor=$fg
$items=@(@('WinGet / App Installer','https://learn.microsoft.com/windows/package-manager/winget/'),@('Git for Windows','https://git-scm.com/download/win'),@('uv','https://docs.astral.sh/uv/getting-started/installation/'),@('Visual C++ Redistributable','https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist'),@('Visual Studio Build Tools','https://visualstudio.microsoft.com/downloads/'),@('CUDA Toolkit','https://developer.nvidia.com/cuda-downloads'))
$y=12;foreach($item in $items){$b=New-Object Windows.Forms.Button;$b.Text=$item[0];$b.Tag=$item[1];$b.Location=New-Object Drawing.Point(15,$y);$b.Size=New-Object Drawing.Size(500,40);$b.BackColor=$panelColor;$b.ForeColor=$fg;$b.Add_Click({param($sender,$event) Open-Official ([string]$sender.Tag)});$d.Controls.Add($b);$y+=47};[void]$d.ShowDialog($form);$d.Dispose()
})
$forgeType.Add_SelectedIndexChanged({$forgePy.Text=switch($forgeType.SelectedIndex){0{'3.13.12'}1{'3.11'}2{'3.10.6'}3{'3.13.12'}}})
$forgeChoose.Add_Click({$p=Select-Folder 'Папка Forge с launch.py' $forgePath.Text;if($p){$r=Resolve-Forge $p;if($r){Register-Install $r (Get-ForgeKind $r);$forgePath.Text=$r;Set-ForgeDetected $r}else{Log 'Forge не найден.'}}})
$forgeInstall.Add_Click({Run-Operation 'Подготовка новой сборки Forge' {New-Forge}})
$forgeUpdate.Add_Click({Run-Operation 'Обновление Forge' {Update-Forge}})
$forgeDeps.Add_Click({Run-Operation 'Зависимости Forge' {Forge-Dependencies}})
$forgeLauncher.Add_Click({Run-Operation 'Создание BAT Forge' {$r=Forge-Root;[void](Forge-Python $r);$cfg=Existing-ForgeProfile $r;if(Make-ForgeLauncher $r $cfg.Uv){$script:ok++}}})
$forgeExtInstall.Add_Click({Run-Operation 'Установка расширения Forge' {Install-ForgeExtension}})
$forgeExtUpdate.Add_Click({Run-Operation 'Обновление расширений Forge' {Update-ForgeExtensions}})
$forgeRun.Add_Click({Run-Operation 'Запуск Forge' {$r=Forge-Root;Open-ForgeLauncher $r;$script:ok++} $false})
Refresh-ProcessPath
$torchChoice.Add_SelectedIndexChanged({if(-not $script:busy){$night=($torchChoice.SelectedIndex -eq 1) -or ($torchChoice.SelectedIndex -eq 2 -and $torchChannel.SelectedIndex -eq 1);Sync-CudaList $cudaChoice $night $false $true};Invalidate-TorchVersions;if($torchChoice.SelectedIndex -eq 2 -and -not $script:busy){Run-Operation 'Получение версий PyTorch' {Load-TorchVersions} $false}})
$torchChannel.Add_SelectedIndexChanged({if(-not $script:busy){Sync-CudaList $cudaChoice ($torchChannel.SelectedIndex -eq 1) $false $true};Invalidate-TorchVersions})
$cudaChoice.Add_TextChanged({if(-not $script:syncCuda){Invalidate-TorchVersions}})
$cudaChoice.Add_DropDown({if(-not $script:busy){$night=($torchChoice.SelectedIndex -eq 1) -or ($torchChoice.SelectedIndex -eq 2 -and $torchChannel.SelectedIndex -eq 1);$key=if($night){'nightly'}else{'stable'};if(-not $script:cudaIndexCache.ContainsKey($key)){Run-Operation 'Получение списка CUDA' {Sync-CudaList $cudaChoice $night $true;Invalidate-TorchVersions;$script:ok++} $false}}})
$forgeTorch.Add_SelectedIndexChanged({if(-not $script:busy){Sync-ForgeTorchControls $true}})
$forgeCudaRefresh.Add_Click({Run-Operation 'Получение версий PyTorch Forge' {Load-ForgeTorchVersions $true} $false})
$forgeCuda.Add_TextChanged({if(-not $script:syncCuda){$forgeTorchVersion.Items.Clear();$forgeTorchVersion.Text=''}})
$forgePy.Add_TextChanged({$forgeTorchVersion.Items.Clear();$forgeTorchVersion.Text=''})
Sync-ForgeTorchControls
$pyVersion.Add_TextChanged({Invalidate-TorchVersions})
$versionsRefresh.Add_Click({Run-Operation 'Получение версий PyTorch' {Sync-CudaList $cudaChoice ($torchChannel.SelectedIndex -eq 1) $true;Load-TorchVersions $true} $false})
Sync-TorchControls
$rootBox.Add_SelectedIndexChanged({Refresh-Env})
$rootBox.Add_Leave({if(-not $script:busy){Refresh-Env}})
$choose.Add_Click({$p=Select-Folder 'Выберите папку установленного ComfyUI' $rootBox.Text;if($p){$r=Add-Root $p;if($r){$rootBox.Text=$r;Refresh-Env;Log "Выбрано: $r"}else{Log 'В выбранной папке не найден ComfyUI.'}}})
$refresh.Add_Click({Refresh-Env;Log 'Список окружений обновлён.'})
$scan.Add_Click({Run-Operation 'Поиск установок ComfyUI' {Find-Roots} $false})
$install.Add_Click({Run-Operation 'Установка ComfyUI' {New-Installation}})
$addonInstall.Add_Click({Run-Operation 'Установка Manager / Crystools' {Do-InstallRecommended}})
$update.Add_Click({Run-Operation 'Обновление ComfyUI' {Do-Update}})
$nodeInstall.Add_Click({Run-Operation 'Установка кастомной ноды' {Do-InstallNode}})
$nodesUpdate.Add_Click({Run-Operation 'Обновление кастомных нод' {Do-UpdateNodes}})
$deps.Add_Click({Run-Operation 'Установка зависимостей' {Do-Deps}})
$comfyRun.Add_Click({Run-Operation 'Запуск ComfyUI' {if(Open-ComfyLauncher (Get-Root)){$script:ok++}else{$script:skip++}} $false})
$launch.Add_Click({Run-Operation 'Создание BAT запуска' {$r=Get-Root;$py=Get-Python $r;if(Make-Launcher $r $py $launchCpu.Checked){$script:ok++}else{$script:skip++}}})
$logOpen.Add_Click({try{[void](Start-Process explorer.exe -ArgumentList (Quote-Arg $script:logDir))}catch{Log $_.Exception.Message}})
$stop.Add_Click({Stop-Current})
$quit.Add_Click({$form.Close()})
$form.Add_FormClosing({param($sender,$e) if($script:busy){$e.Cancel=$true;Log 'Сначала остановите текущую операцию.'}})
function Test-ManagedFileWrites {
$testDir=Join-Path ([IO.Path]::GetTempPath()) ('ShaDar-write-test-'+[Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($testDir)
try {
$json=Join-Path $testDir 'installations.json'
Write-MaintenanceText $json '[]'
Write-MaintenanceText $json '[{"Path":"test"}]'
if([IO.File]::ReadAllText($json) -cne '[{"Path":"test"}]'){throw 'JSON replacement failed'}
$bat=Join-Path $testDir 'Start-ShaDar-Forge.bat'
Write-ManagedLauncher $bat @('@echo off','echo first')
Write-ManagedLauncher $bat @('@echo off','echo second')
if(([IO.File]::ReadAllLines($bat))[1] -cne 'echo second'){throw 'BAT replacement failed'}
$config=Join-Path $testDir 'ui-config.json'
Write-SettingsBytes $config ([byte[]](1,2,3))
Write-SettingsBytes $config ([byte[]](239,187,191,123,125))
if([Convert]::ToBase64String([IO.File]::ReadAllBytes($config)) -cne [Convert]::ToBase64String([byte[]](239,187,191,123,125))){throw 'Settings replacement failed'}
$large=New-Object byte[] (9MB+1);$large[0]=17;$large[$large.Length-1]=91
$inputFile=[IO.MemoryStream]::new($large)
try{Write-SettingsStream $config $inputFile $large.Length}finally{$inputFile.Dispose()}
if((Get-Item -LiteralPath $config).Length -ne $large.Length){throw 'Large settings replacement failed'}
$check=[IO.File]::OpenRead($config);try{if($check.ReadByte() -ne 17){throw 'Large settings content failed'};[void]$check.Seek(-1,[IO.SeekOrigin]::End);if($check.ReadByte() -ne 91){throw 'Large settings tail failed'}}finally{$check.Dispose()}
if(@(Get-ChildItem -LiteralPath $testDir -Force).Count -ne 3){throw 'Unexpected backup or temporary file'}
Write-Host 'SHADAR_WRITE_TEST_OK'
Log 'Самопроверка записи: JSON, BAT, настройки — OK, резервные файлы не созданы.'
}finally{
foreach($name in @('installations.json','Start-ShaDar-Forge.bat','ui-config.json')){
$p=Join-Path $testDir $name;if([IO.File]::Exists($p)){[IO.File]::Delete($p)}
}
[IO.Directory]::Delete($testDir,$false)
}
}
if($env:SHADAR_SMOKE_TEST -eq '1'){Test-ManagedFileWrites}
# Quick discovery without scanning the entire disk at startup.
Load-Library
$launchDir=if($env:SHADAR_LAUNCH_DIR){$env:SHADAR_LAUNCH_DIR}else{Split-Path -Parent $env:SHADAR_MANAGER_FILE}
foreach($p in @($launchDir,(Get-Location).Path,(Join-Path $env:USERPROFILE 'ComfyUI'),(Join-Path $env:USERPROFILE 'Documents\ComfyUI'))){[void](Add-Root $p)}
foreach($d in [IO.DriveInfo]::GetDrives()){
if($d.DriveType -eq 'Fixed' -and $d.IsReady){
foreach($n in @('ComfyUI','ComfyUI_windows_portable','ComfyUI_1','ComfyUI_2','ComfyUI_3')){
$p=Join-Path $d.RootDirectory.FullName $n;[void](Add-Root $p)
if(Test-Path -LiteralPath $p -PathType Container){foreach($sub in (Get-ChildItem -LiteralPath $p -Directory -ErrorAction SilentlyContinue | Where-Object {$_.Name -like 'ComfyUI*' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)})){[void](Add-Root $sub.FullName)}}
}
}
}
foreach($drive in [IO.DriveInfo]::GetDrives()){if($drive.DriveType -eq 'Fixed' -and $drive.IsReady){foreach($n in @('Forge','Forge Neo','Forge Classic','sd-webui-forge-neo','sd-webui-forge-classic','sd-webui-forge-neo-torch','stable-diffusion-webui-forge')){Add-Detected (Join-Path $drive.RootDirectory.FullName $n)}}}
if($rootBox.Items.Count){$rootBox.SelectedIndex=0;Refresh-Env}
if($forgePath.Items.Count){$forgePath.SelectedIndex=0}
$script:loadingLibrary=$false;Save-Library;Refresh-Library
Log 'v0.2.31: миграция Forge поддерживает отдельную актуализацию ограничений основных ползунков с сохранением значений и видимости.'
Log 'v0.2.29: редактирование NO_PROXY в родном BAT Forge с сохранением остальных исключений и аргументов.'
Log 'v0.2.28: восстановлен подбор совместимых версий PyTorch как в v0.2.26, без принудительной привязки torchaudio.'
Log 'v0.2.27: выбор uv/pip при установке, отдельный вопрос CLIP для Forge Original, исправление путей и проверки зависимостей.'
Log 'v0.2.26: пересоздание venv, смена PyTorch и замена компонентов без автоматических резервных копий.'
Log 'v0.2.25: независимый выбор родного BAT или BAT ShaDar для редактора аргументов и запуска Forge.'
Log 'v0.2.24: обратная миграция PRESET+TORCH215 -> PY313; неизвестный переход версии не считается успешным.'
Log 'v0.2.23: исправлено открытие окна миграции Forge; проверяются только нестандартные пути настроек, без проверки флагов BAT.'
Log 'v0.2.22: обновление зависимостей с выбором PyTorch; перенос и адаптация настроек Forge; упрощённые кнопки.'
Log 'v0.2.21: привычные обозначения размеров КБ, МБ, ГБ и ТБ.'
Log 'v0.2.20: размеры кэшей, итог очистки и отдельный учёт занятых файлов.'
Log 'v0.2.19: выборочная очистка кэшей uv, pip, Triton, PyTorch, CUDA и шейдеров.'
Log 'v0.2.18: перенос расширений и нод, копирование или Git, актуализация списка сборок.'
Log 'v0.2.17: адаптация настроек выбранного Forge; анализ версии, типов и папок.'
Log 'v0.2.16: скрытие пресетов в старом и новом Forge Neo (PresetArch / builtin.json).'
Log 'v0.2.15: исправлено обнаружение аргументов Forge из preload.py встроенных расширений; диагностика списка пресетов.'
Log 'v0.2.14: выбор скрываемых пресетов Forge; --disable-preset со значениями через пробел, чтение из выбранной сборки.'
Log 'v0.2.13: миграция старых настроек Forge Neo (PY313 -> PRESET+TORCH215), без автоматического архива.'
Log 'v0.2.12: смена PyTorch в существующем venv без пересоздания; официальный каталог, dry-run, список прежних пакетов и проверка.'
Log 'v0.2.11: защита только PyTorch; общий официальный каталог Stable/Nightly для ComfyUI, Forge и новых venv.'
Log 'v0.2.10: галочка NO_PROXY в настройках BAT Forge; выбор сохраняется и не меняется при запуске.'
Log 'v0.2.9: проверка uv по исходникам установленной сборки; добавлена экспериментальная ветка torch.'
Log 'v0.2.6: обычный venv и .venv, пересоздание на прежнем месте без резервной копии, штатный PyTorch при подготовке venv.'
Log 'Обслуживание, новая установка и BAT запуска разделены. PyTorch: Latest stable / Latest nightly / конкретная версия.'
Log 'Manager и Crystools устанавливаются через Git в custom_nodes. Галочки действуют также для кнопки доустановки. Встроенный Manager не включается автоматически.'
Log 'Новые установки проверяют Git, uv и VC++ Runtime; при отсутствии предлагают WinGet. Build Tools и CUDA Toolkit — отдельно.'
Log 'Защита только PyTorch: torch, torchvision, torchaudio. Остальные пакеты — по requirements.txt; dry-run и проверка сохранены.'
Log 'Git: безопасное fast-forward обновление даже при локальных правках; при конфликте Git остановится.'
Log 'Git: проверка доступа перед клонированием, прогресс и тайм-аут при отсутствии вывода. Настройки Git не изменяются.'
Log 'Остановка не откатывает изменения, уже сделанные Git или uv. Перед обслуживанием закройте ComfyUI.'
$form.Add_Shown({Write-Host 'SHADAR_UI_READY';Log 'Главное окно открыто.'})
if($env:SHADAR_SMOKE_TEST -eq '1'){
$smokeTimer=New-Object Windows.Forms.Timer;$smokeTimer.Interval=1200
$smokeTimer.Add_Tick({$smokeTimer.Stop();$form.Close()})
$form.Add_Shown({$smokeTimer.Start()})
}
[void]$form.ShowDialog();if($smokeTimer){$smokeTimer.Dispose()};$form.Dispose()
