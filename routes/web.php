<?php

use App\Http\Controllers\DonHangController;
use App\Http\Controllers\StoreController;
use App\Http\Middleware\RequireStoreAdmin;
use Illuminate\Support\Facades\Route;

Route::get('/api/store', [StoreController::class, 'index'])->middleware('throttle:120,1');
Route::post('/api/store/action', [StoreController::class, 'action'])->middleware('throttle:120,1');
Route::controller(DonHangController::class)->prefix('api')->middleware('throttle:120,1')->group(function () {
    Route::post('don-hang', 'store');
    Route::post('don-hang/tra-cuu', 'lookup');
    Route::prefix('admin')->middleware(RequireStoreAdmin::class)->group(function () {
        Route::get('don-hang', 'index');
        Route::get('don-hang/{id}', 'show')->whereNumber('id');
        Route::patch('don-hang/{id}/trang-thai', 'update')->whereNumber('id');
        Route::get('thong-ke', 'statistics');
    });
});

Route::view('/', 'welcome');
