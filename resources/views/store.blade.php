<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <meta name="description" content="Siêu thị DT — Yến sào và rong nho Khánh Hòa">
    <title>Siêu thị DT — DT Group</title>
    @viteReactRefresh
    @vite('resources/frontend/main.tsx')
</head>
<body>
    <div id="root"></div>
</body>
</html>
