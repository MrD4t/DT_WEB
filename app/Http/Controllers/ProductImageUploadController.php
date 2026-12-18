<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class ProductImageUploadController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'sku' => ['required', 'string', 'max:64'],
            'images' => ['required', 'array', 'min:1', 'max:20'],
            'images.*' => ['required', 'image', 'mimes:jpg,jpeg,png,webp,gif', 'max:10240'],
        ], [
            'sku.required' => 'Vui lòng nhập mã SKU trước khi tải ảnh lên.',
            'images.required' => 'Vui lòng chọn ít nhất một ảnh.',
            'images.*.image' => 'Tệp tải lên phải là hình ảnh hợp lệ.',
            'images.*.mimes' => 'Chỉ hỗ trợ định dạng ảnh jpg, jpeg, png, webp, gif.',
            'images.*.max' => 'Mỗi ảnh tối đa 10 MB.',
        ]);

        $skuFolder = strtolower(trim($data['sku']));
        $skuFolder = preg_replace('/[^a-z0-9_-]+/', '-', $skuFolder) ?? '';
        $skuFolder = trim($skuFolder, '-_');

        if ($skuFolder === '') {
            throw ValidationException::withMessages([
                'sku' => ['Mã SKU không hợp lệ để tạo thư mục ảnh.'],
            ]);
        }

        $targetDir = public_path('images/products/'.$skuFolder);
        File::ensureDirectoryExists($targetDir);

        $urls = [];
        foreach ($data['images'] as $file) {
            $ext = strtolower($file->getClientOriginalExtension() ?: $file->extension() ?: 'webp');
            $rawName = pathinfo($file->getClientOriginalName(), PATHINFO_FILENAME);
            $baseName = Str::slug($rawName) ?: $skuFolder;

            $filename = $baseName.'.'.$ext;
            $counter = 2;
            while (File::exists($targetDir.DIRECTORY_SEPARATOR.$filename)) {
                $filename = $baseName.'-'.$counter.'.'.$ext;
                $counter++;
            }

            $file->move($targetDir, $filename);
            $urls[] = '/images/products/'.$skuFolder.'/'.$filename;
        }

        return response()->json([
            'folder' => '/images/products/'.$skuFolder,
            'urls' => $urls,
        ], 201);
    }
}
