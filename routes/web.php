<?php

use App\Http\Controllers\StoreController;
use Illuminate\Support\Facades\Route;

Route::get('/api/store', [StoreController::class, 'index'])->middleware('throttle:120,1');
Route::post('/api/store/action', [StoreController::class, 'action'])->middleware('throttle:120,1');
Route::view('/{path?}', 'store')->where('path', '^(?!api(?:/|$)).*');
