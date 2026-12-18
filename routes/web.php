<?php

use App\Http\Controllers\ProductImageUploadController;
use Illuminate\Support\Facades\Route;

Route::post('/api/admin/upload-product-images', [ProductImageUploadController::class, 'store']);

Route::get('/{any}', function () {
    return view('app');
})->where('any', '^(?!api).*$');
