import React, { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState } from 'react';
import type { Banner, CartItem, DanhMuc, DatabaseSchema, DonHang, KhuyenMai, QuyCach, SanPham, StockImportReceipt, StoreSettings, TrangThaiDonHang } from '../types';
import { isValidDatabaseSchema } from '../utils/format';

export interface VariantInput {
  ma_quy_cach?: number;
  sku: string;
  ten_quy_cach: string;
  thu_tu: number;
  gia_ban: number;
  so_luong_ton: number;
  hien_thi: 0 | 1;
  imageUrls: string[];
}


const EMPTY_DB: DatabaseSchema = { danh_muc: [], san_pham: [], quy_cach: [], san_pham_danh_muc: [], anh_quy_cach: [], banner: [], khuyen_mai: [], san_pham_khuyen_mai: [], khach_hang: [], danh_gia_san_pham: [], xac_thuc_otp: [], quan_tri_vien: [], don_hang: [], chi_tiet_don_hang: [] };
const CART_KEY = 'dt_laravel_cart_v1';
type Result = { ok: boolean; error?: string; otpDemo?: string; order?: DonHang; maSanPham?: number; receipt?: StockImportReceipt };
type Snapshot = { db: DatabaseSchema; session: { currentCustomerId: number | null; currentAdminId: number | null }; settings: StoreSettings; stockReceipts: StockImportReceipt[]; csrfToken: string };
const DEFAULT_SETTINGS: StoreSettings = { companyName: 'Siêu thị DT', hotline: '0833 41 6868', salesPhone: '0833 41 6868', email: 'cskh@dtfood.vn', address: 'Nha Trang, Khánh Hòa', freeShippingThreshold: 500000, defaultShippingFee: 30000 };
function readCart(): CartItem[] {
  try {
    const value = JSON.parse(localStorage.getItem(CART_KEY) || '[]');
    return Array.isArray(value) ? value.filter((c) => Number.isInteger(c?.ma_quy_cach) && Number.isInteger(c?.so_luong) && c.so_luong > 0 && c.so_luong <= 10000) : [];
  } catch { return []; }
}

function useStoreValue() {
  const [db, setDb] = useState<DatabaseSchema>(EMPTY_DB);
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [session, setSession] = useState<Snapshot['session']>({ currentAdminId: null, currentCustomerId: null });
  const [settings, setSettings] = useState(DEFAULT_SETTINGS);
  const [cart, setCart] = useState<CartItem[]>(readCart);
  const [stockReceipts, setStockReceipts] = useState<StockImportReceipt[]>([]);
  const [toast, setToast] = useState<string | null>(null);
  const queue = useRef<Promise<unknown>>(Promise.resolve());
  const showToast = useCallback((message: string) => setToast(message), []);
  const apply = useCallback((data: Snapshot) => {
    if (!isValidDatabaseSchema(data.db)) throw new Error('Dữ liệu máy chủ không hợp lệ.');
    setDb(data.db); setSession(data.session); setSettings(data.settings); setStockReceipts(data.stockReceipts);
    const meta = document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]');
    if (meta) meta.content = data.csrfToken;
  }, []);
  const reloadFromJson = useCallback(async () => {
    try {
      const response = await fetch('/api/store', { credentials: 'same-origin', headers: { Accept: 'application/json' }, cache: 'no-store' });
      if (!response.ok) throw new Error('Không thể kết nối dữ liệu cửa hàng.');
      apply(await response.json()); setLoadError(null);
    } catch (error) { setLoadError(error instanceof Error ? error.message : 'Lỗi kết nối.'); }
    finally { setLoading(false); }
  }, [apply]);
  useEffect(() => { void reloadFromJson(); }, [reloadFromJson]);
  useEffect(() => { try { localStorage.setItem(CART_KEY, JSON.stringify(cart)); } catch { /* Browser storage can be unavailable. */ } }, [cart]);
  useEffect(() => { if (toast) { const timer = setTimeout(() => setToast(null), 4000); return () => clearTimeout(timer); } }, [toast]);

  const send = useCallback((action: string, payload: Record<string, unknown> = {}, message?: string): Promise<Result> => {
    const task = queue.current.then(async (): Promise<Result> => {
      try {
        const response = await fetch('/api/store/action', {
          method: 'POST', credentials: 'same-origin',
          headers: { 'Content-Type': 'application/json', Accept: 'application/json', 'X-CSRF-TOKEN': document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content || '' },
          body: JSON.stringify({ action, payload }),
        });
        const data = await response.json();
        if (!response.ok || !data.ok) {
          const validation = data.errors ? Object.values(data.errors).flat().join(' ') : null;
          throw new Error(validation || data.message || 'Không thể thực hiện thao tác.');
        }
        apply(data);
        if (message) showToast(message);
        return data as Result;
      } catch (error) {
        const message = error instanceof Error ? error.message : 'Lỗi kết nối máy chủ.';
        showToast(message); return { ok: false, error: message };
      }
    });
    queue.current = task;
    return task;
  }, [apply, showToast]);

  const currentCustomer = db.khach_hang.find((c) => c.ma_khach_hang === session.currentCustomerId) ?? null;
  const currentAdmin = db.quan_tri_vien.find((a) => a.ma_quan_tri_vien === session.currentAdminId && a.dang_hoat_dong === 1) ?? null;
  const addToCart = useCallback((id: number, amount = 1) => {
    const variant = db.quy_cach.find((q) => q.ma_quy_cach === id && q.hien_thi === 1);
    const product = variant && db.san_pham.find((p) => p.ma_san_pham === variant.ma_san_pham && p.hien_thi === 1);
    if (!variant || !product || variant.so_luong_ton < 1 || !Number.isInteger(amount) || amount < 1) { showToast('Quy cách hiện không đủ hàng.'); return; }
    setCart((previous) => {
      const found = previous.find((c) => c.ma_quy_cach === id);
      const quantity = Math.min(variant.so_luong_ton, (found?.so_luong || 0) + amount);
      return found ? previous.map((c) => c.ma_quy_cach === id ? { ...c, so_luong: quantity } : c) : [...previous, { ma_quy_cach: id, so_luong: quantity }];
    });
    showToast(`Đã thêm ${product.ten_san_pham} (${variant.ten_quy_cach}) vào giỏ hàng`);
  }, [db, showToast]);
  const removeFromCart = (id: number) => setCart((previous) => previous.filter((c) => c.ma_quy_cach !== id));
  const updateCartQty = (id: number, amount: number) => {
    if (amount <= 0) { removeFromCart(id); return; }
    const variant = db.quy_cach.find((q) => q.ma_quy_cach === id);
    if (!variant || variant.so_luong_ton < 1) { showToast('Sản phẩm đã hết hàng.'); return; }
    setCart((previous) => previous.map((c) => c.ma_quy_cach === id ? { ...c, so_luong: Math.min(Math.floor(amount), variant.so_luong_ton) } : c));
  };
  const clearCart = () => setCart([]);
  const placeOrder = async (payload: { ten_nguoi_nhan: string; so_dien_thoai_nhan: string; dia_chi_giao: string; ghi_chu?: string }) => {
    const result = await send('checkout', { ...payload, cart }, 'Đặt hàng thành công.');
    if (result.ok) setCart([]);
    return result;
  };
  return {
    db, loading, loadError, settings, toast, showToast, cart, currentAdmin, currentCustomer,
    dataSource: 'mysql' as const,
    cartCount: cart.filter((c) => db.quy_cach.some((q) => q.ma_quy_cach === c.ma_quy_cach)).length,
    addToCart, updateCartQty, removeFromCart, clearCart, placeOrder, stockReceipts,
    requestOtp: (phone: string) => send('otp_request', { phone }),
    verifyOtp: (phone: string, code: string) => send('otp_verify', { phone, code }),
    adminLogin: (username: string, password: string) => send('admin_login', { username, password }, 'Đăng nhập quản trị thành công.'),
    logoutAdmin: () => send('logout_admin'), logoutCustomer: () => send('logout_customer'),
    updateCustomerProfile: (data: { ho_ten: string; email: string; dia_chi: string }) => send('profile', data, 'Đã cập nhật hồ sơ.'),
    lookupOrder: (code: string, phone: string) => send('lookup', { code, phone }),
    saveCategory: (data: Omit<DanhMuc, 'ma_danh_muc'> & { ma_danh_muc?: number }) => send('category_save', data, 'Đã lưu danh mục.'),
    deleteCategory: (id: number) => send('category_delete', { id }, 'Đã xóa danh mục.'),
    saveProduct: (product: Omit<SanPham, 'ma_san_pham'> & { ma_san_pham?: number }, variants: VariantInput[], promotionIds: number[], extraCategoryIds: number[] = []) => send('product_save', { product, variants, promotionIds, extraCategoryIds }, 'Đã lưu sản phẩm và quy cách.'),
    deleteProduct: (id: number) => send('product_delete', { id }, 'Đã xóa sản phẩm.'),
    toggleProductVisibility: (id: number) => send('product_toggle', { id }),
    updateVariantStock: (id: number, quantity: number) => send('stock_update', { id, quantity }),
    importVariantStock: (payload: { ma_phieu?: string; nha_cung_cap: string; ghi_chu?: string; items: { ma_quy_cach: number; so_luong_nhap: number; don_gia_nhap: number }[] }) => send('stock_import', payload, 'Đã nhập hàng vào kho.'),
    submitReview: (ma_san_pham: number, so_sao: number, binh_luan: string) => send('review', { ma_san_pham, so_sao, binh_luan }, 'Đã lưu đánh giá.'),
    saveBanner: (data: Omit<Banner, 'ma_banner'> & { ma_banner?: number }) => send('banner_save', data, 'Đã lưu banner.'),
    deleteBanner: (id: number) => send('banner_delete', { id }), toggleBannerVisibility: (id: number) => send('banner_toggle', { id }),
    savePromotion: (data: Omit<KhuyenMai, 'ma_khuyen_mai'> & { ma_khuyen_mai?: number }) => send('promotion_save', data, 'Đã lưu khuyến mại.'),
    deletePromotion: (id: number) => send('promotion_delete', { id }),
    toggleProductPromotion: (ma_san_pham: number, ma_khuyen_mai: number) => send('promotion_toggle', { ma_san_pham, ma_khuyen_mai }),
    updateOrderStatus: (id: number, status: TrangThaiDonHang, reason?: string) => send('order_status', { id, status, reason }, 'Đã cập nhật trạng thái đơn.'),
    addAdminAccount: (username: string, password: string) => send('admin_add', { username, password }, 'Đã thêm quản trị viên.'),
    toggleAdminActive: (id: number) => send('admin_toggle', { id }),
    reloadFromJson, exportDatabaseJson: () => JSON.stringify(db, null, 2),
    importDatabaseJson: (_raw: string) => ({ ok: false, error: 'Dữ liệu đang lưu trên máy chủ. Vui lòng chỉnh bằng các trang quản trị.' }),
  };
}
const StoreContext = createContext<ReturnType<typeof useStoreValue> | null>(null);
export const StoreProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const value = useStoreValue();
  return <StoreContext.Provider value={value}>{children}</StoreContext.Provider>;
};
export function useStore() {
  const value = useContext(StoreContext);
  if (!value) throw new Error('useStore must be used inside StoreProvider');
  return value;
}
