# Test URLs
$BASE_URL = "http://localhost"

# 1. Health Check
Write-Host "`n1. Checking API Health..." -ForegroundColor Cyan
try {
    $health = Invoke-RestMethod -Uri "$BASE_URL/" -Method Get
    Write-Host "Success: $($health.message)" -ForegroundColor Green
}
catch {
    Write-Host "Failed to connect to $BASE_URL" -ForegroundColor Red
    exit
}

# 2. Create a Task
Write-Host "`n2. Creating a new task..." -ForegroundColor Cyan
$body = @{ title = "Test Task via PowerShell" } | ConvertTo-Json
try {
    $newTask = Invoke-RestMethod -Uri "$BASE_URL/tasks" -Method Post -Body $body -ContentType "application/json"
    Write-Host "Created Task ID: $($newTask.id)" -ForegroundColor Green
    $taskId = $newTask.id
}
catch {
    Write-Host "Failed to create task: $_" -ForegroundColor Red
    exit
}

# 3. List Tasks
Write-Host "`n3. Listing all tasks..." -ForegroundColor Cyan
$tasks = Invoke-RestMethod -Uri "$BASE_URL/tasks" -Method Get
$tasks | Format-Table id, title, completed

# 4. Update Task
if ($taskId) {
    Write-Host "`n4. Updating Task ID $taskId..." -ForegroundColor Cyan
    $updateBody = @{ completed = $true; title = "Updated Task Title" } | ConvertTo-Json
    Invoke-RestMethod -Uri "$BASE_URL/tasks/$taskId" -Method Put -Body $updateBody -ContentType "application/json" | Out-Null
    Write-Host "Task updated." -ForegroundColor Green
}

# 5. Verify Update
Write-Host "`n5. Verifying Update..." -ForegroundColor Cyan
$verifiedTask = Invoke-RestMethod -Uri "$BASE_URL/tasks" -Method Get | Where-Object { $_.id -eq $taskId }
$verifiedTask | Format-Table id, title, completed

# 6. Delete Task
if ($taskId) {
    Write-Host "`n6. Deleting Task ID $taskId..." -ForegroundColor Cyan
    Invoke-RestMethod -Uri "$BASE_URL/tasks/$taskId" -Method Delete | Out-Null
    Write-Host "Task deleted." -ForegroundColor Green
}

# 7. Final List
Write-Host "`n7. Final Task List (Should be empty of our test task)..." -ForegroundColor Cyan
$finalTasks = Invoke-RestMethod -Uri "$BASE_URL/tasks" -Method Get
if ($finalTasks) {
    $finalTasks | Format-Table id, title, completed
}
else {
    Write-Host "No tasks found." -ForegroundColor Yellow
}
