import React, { useEffect, useMemo, useState } from 'react';
import { Link, NavLink, Outlet, useLocation, useNavigate } from 'react-router-dom';
import {
  ChevronLeft,
  ChevronRight,
  ClipboardCheck,
  Database,
  ExternalLink,
  FolderTree,
  Image as ImageIcon,
  LayoutDashboard,
  LogOut,
  Menu,
  Package,
  PackagePlus,
  Percent,
  ReceiptText,
  Shield,
  Store,
  Users,
  X,
} from 'lucide-react';
import { useStore } from '../context/StoreContext';
import { ConfirmDialog } from './ConfirmDialog';
import { resolveAssetUrl } from '../utils/format';

interface AdminNavItem {
  to: string;
  label: string;
  icon: React.ReactNode;
  badge?: number;
}

interface AdminNavGroup {
  groupLabel: string;
  items: AdminNavItem[];
}

export const AdminLayout: React.FC = () => {
  const { db, currentAdmin, logoutAdmin, toast, dataSource } = useStore();
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [sidebarCollapsed, setSidebarCollapsed] = useState(false);
  const [confirmLogout, setConfirmLogout] = useState(false);
  const navigate = useNavigate();
  const { pathname } = useLocation();
  const pendingOrderCount = db.don_hang.filter((d) => d.trang_thai === 'cho_xac_nhan').length;

  useEffect(() => {
    setSidebarOpen(false);
  }, [pathname]);

  useEffect(() => {
    if (!sidebarOpen) return;
    const prev = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setSidebarOpen(false);
    };
    window.addEventListener('keydown', onKeyDown);
    return () => {
      document.body.style.overflow = prev;
      window.removeEventListener('keydown', onKeyDown);
    };
  }, [sidebarOpen]);

  const navGroups: AdminNavGroup[] = [
    {
      groupLabel: 'Vận hành & Đơn hàng',
      items: [
        { to: '/admin/tong-quan', label: 'Tổng quan', icon: <LayoutDashboard size={17} /> },
        {
          to: '/admin/xac-nhan-don',
          label: 'Xác nhận đơn',
          icon: <ClipboardCheck size={17} />,
          badge: pendingOrderCount,
        },
        { to: '/admin/don-hang', label: 'Đơn hàng COD', icon: <ReceiptText size={17} /> },
        { to: '/admin/nhap-hang', label: 'Quản lý kho', icon: <PackagePlus size={17} /> },
      ],
    },
    {
      groupLabel: 'Danh mục & Tiếp thị',
      items: [
        { to: '/admin/quan-ly-san-pham', label: 'Quản lý sản phẩm', icon: <Package size={17} /> },
        { to: '/admin/quan-ly-danh-muc', label: 'Quản lý danh mục', icon: <FolderTree size={17} /> },
        { to: '/admin/khuyen-mai', label: 'Khuyến mãi', icon: <Percent size={17} /> },
        { to: '/admin/banner', label: 'Quản lý Banner', icon: <ImageIcon size={17} /> },
      ],
    },
    {
      groupLabel: 'Tài khoản & Dữ liệu',
      items: [
        { to: '/admin/khach-hang', label: 'Khách hàng & OTP', icon: <Users size={17} /> },
        { to: '/admin/quan-tri-vien', label: 'Quản trị viên', icon: <Shield size={17} /> },
        { to: '/admin/database-json', label: 'Database JSON', icon: <Database size={17} /> },
      ],
    },
  ];

  const allItems = navGroups.flatMap((g) => g.items);
  const activeNav =
    allItems.find((item) => pathname === item.to || pathname.startsWith(`${item.to}/`)) ??
    allItems[0];

  const breadcrumbs = useMemo(() => {
    const crumbs: { label: string; to?: string }[] = [
      { label: 'Quản trị', to: '/admin/tong-quan' },
    ];
    if (!activeNav) return crumbs;
    if (pathname === activeNav.to) {
      crumbs.push({ label: activeNav.label });
      return crumbs;
    }
    crumbs.push({ label: activeNav.label, to: activeNav.to });
    const subSegment = pathname.slice(activeNav.to.length + 1);
    if (subSegment === 'them') {
      crumbs.push({ label: 'Thêm mới' });
    } else if (subSegment) {
      crumbs.push({ label: `Chi tiết #${subSegment}` });
    }
    return crumbs;
  }, [activeNav, pathname]);

  const dataSourceLabel =
    dataSource === 'json'
      ? 'database.json'
      : dataSource === 'imported'
      ? 'JSON đã nạp'
      : 'LocalStorage';

  const adminName = currentAdmin?.ten_dang_nhap || 'Admin';
  const adminInitial = adminName.charAt(0).toUpperCase();

  const renderSidebarContent = (compact = false) => (
    <div className="flex h-full flex-col bg-white text-stone-800">
      {/* Brand Header */}
      <div
        className={`flex h-16 items-center border-b border-stone-200/80 ${
          compact ? 'justify-center px-2' : 'justify-between gap-3 px-4'
        }`}
      >
        <Link
          to="/admin/tong-quan"
          title="DT FOOD Admin"
          className={`flex items-center min-w-0 ${compact ? 'justify-center' : 'gap-2.5'}`}
        >
          <div className="grid h-9 w-9 shrink-0 place-items-center rounded-xl border border-brand-200/80 bg-brand-50/70 p-1">
            <img
              src={resolveAssetUrl('/images/logo.png')}
              alt="DT FOOD"
              className="h-full w-full object-contain"
            />
          </div>
          {!compact && (
            <div className="min-w-0">
              <strong className="block truncate text-sm font-extrabold tracking-tight text-stone-900">
                DT FOOD Admin
              </strong>
              <span className="inline-flex items-center gap-1.5 text-[11px] font-medium text-stone-500">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" aria-hidden="true" />
                <span className="truncate">{dataSourceLabel}</span>
              </span>
            </div>
          )}
        </Link>

        {!compact && (
          <button
            type="button"
            className="inline-flex h-8 w-8 items-center justify-center rounded-lg text-stone-400 hover:bg-stone-100 hover:text-stone-700 md:hidden"
            onClick={() => setSidebarOpen(false)}
            aria-label="Đóng menu quản trị"
          >
            <X size={18} />
          </button>
        )}
      </div>

      {/* Grouped Navigation */}
      <nav
        className={`flex-1 space-y-5 overflow-y-auto py-4 ${compact ? 'px-2' : 'px-3'}`}
        aria-label="Menu quản trị"
      >
        {navGroups.map((group) => (
          <div key={group.groupLabel}>
            {!compact ? (
              <div className="mb-1.5 px-2.5 text-[10.5px] font-bold uppercase tracking-wider text-stone-400">
                {group.groupLabel}
              </div>
            ) : (
              <div className="mx-auto mb-2 h-px w-6 bg-stone-200" aria-hidden="true" />
            )}
            <div className="space-y-0.5">
              {group.items.map((item) => (
                <NavLink
                  key={item.to}
                  to={item.to}
                  title={compact ? item.label : undefined}
                  aria-label={compact ? item.label : undefined}
                  className={({ isActive }) =>
                    `relative flex items-center rounded-lg text-[13px] transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand-500/40 ${
                      compact ? 'h-10 justify-center px-0' : 'gap-2.5 px-3 py-2'
                    } ${
                      isActive
                        ? 'bg-brand-50 text-brand-700 font-bold ring-1 ring-brand-200/70'
                        : 'font-medium text-stone-600 hover:bg-stone-100/80 hover:text-stone-900'
                    }`
                  }
                >
                  <span className="shrink-0" aria-hidden="true">
                    {item.icon}
                  </span>
                  {!compact && <span className="truncate flex-1">{item.label}</span>}
                  {item.badge !== undefined && item.badge > 0 && (
                    <span
                      className={`inline-flex shrink-0 items-center justify-center rounded-full bg-amber-500 font-bold leading-none text-white tabular-nums ${
                        compact
                          ? 'absolute top-1 right-1 h-4 min-w-[16px] px-1 text-[10px]'
                          : 'ml-auto h-5 min-w-[20px] px-1.5 text-[11px]'
                      }`}
                    >
                      {item.badge > 99 ? '99+' : item.badge}
                    </span>
                  )}
                </NavLink>
              ))}
            </div>
          </div>
        ))}
      </nav>

      {/* Footer User & Quick Links */}
      <div className={`space-y-2 border-t border-stone-200/80 ${compact ? 'p-2' : 'p-3'}`}>
        {!compact && (
          <div className="flex items-center gap-2.5 rounded-lg bg-stone-50 px-2.5 py-2 border border-stone-200/70">
            <span
              className="inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-brand-600 text-xs font-extrabold text-white"
              aria-hidden="true"
            >
              {adminInitial}
            </span>
            <div className="min-w-0 flex-1">
              <div className="truncate text-xs font-bold text-stone-900">{adminName}</div>
              <div className="text-[11px] text-stone-500">Quản trị viên</div>
            </div>
          </div>
        )}

        <Link
          to="/"
          title="Xem trang bán hàng"
          aria-label="Xem trang bán hàng"
          className={`flex h-9 w-full items-center justify-center rounded-lg border border-stone-200 bg-white text-xs font-semibold text-stone-700 transition-colors hover:border-brand-400 hover:bg-brand-50/40 hover:text-brand-700 ${
            compact ? 'px-0' : 'gap-2 px-3'
          }`}
        >
          <Store size={15} aria-hidden="true" />
          {!compact && (
            <>
              <span>Xem cửa hàng</span>
              <ExternalLink size={12} className="text-stone-400" aria-hidden="true" />
            </>
          )}
        </Link>

        <button
          type="button"
          title={`Đăng xuất (${adminName})`}
          aria-label="Đăng xuất quản trị"
          className={`flex h-9 w-full items-center justify-center rounded-lg border border-red-200/80 bg-red-50/60 text-xs font-semibold text-red-700 transition-colors hover:bg-red-600 hover:border-red-600 hover:text-white ${
            compact ? 'px-0' : 'gap-2 px-3'
          }`}
          onClick={() => setConfirmLogout(true)}
        >
          <LogOut size={15} aria-hidden="true" />
          {!compact && <span className="truncate">Đăng xuất</span>}
        </button>
      </div>
    </div>
  );

  return (
    <div className="admin-shell flex min-h-screen bg-[#f6f7f5] text-stone-900">
      {/* Tablet (md) Icon-Only Sidebar */}
      <aside className="hidden md:block lg:hidden sticky top-0 h-screen w-16 shrink-0 border-r border-stone-200/90">
        {renderSidebarContent(true)}
      </aside>

      {/* Desktop (lg+) Collapsible Sidebar */}
      <aside
        className={`hidden lg:block sticky top-0 h-screen shrink-0 border-r border-stone-200/90 transition-[width] duration-200 ${
          sidebarCollapsed ? 'w-16' : 'w-64'
        }`}
      >
        {renderSidebarContent(sidebarCollapsed)}
      </aside>

      {/* Mobile (< md) Slide-Over Drawer */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 z-50 md:hidden"
          role="dialog"
          aria-modal="true"
          aria-label="Menu quản trị"
        >
          <div
            className="fixed inset-0 bg-stone-950/40 backdrop-blur-[1px]"
            onClick={() => setSidebarOpen(false)}
            aria-hidden="true"
          />
          <aside className="fixed inset-y-0 left-0 z-10 w-72 max-w-[85vw] shadow-xl">
            {renderSidebarContent(false)}
          </aside>
        </div>
      )}

      {/* Main Content Area */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between gap-3 border-b border-stone-200/90 bg-white/95 px-4 sm:px-6 backdrop-blur">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-stone-200 bg-white px-3 text-xs font-semibold text-stone-700 hover:bg-stone-50 md:hidden"
              onClick={() => setSidebarOpen(true)}
              aria-expanded={sidebarOpen}
              aria-label="Mở menu quản trị"
            >
              <Menu size={16} aria-hidden="true" />
              <span>Menu</span>
            </button>

            <button
              type="button"
              className="hidden lg:inline-flex h-8 w-8 items-center justify-center rounded-lg border border-stone-200 bg-white text-stone-500 transition-colors hover:border-brand-300 hover:bg-brand-50 hover:text-brand-700"
              onClick={() => setSidebarCollapsed((c) => !c)}
              aria-label={sidebarCollapsed ? 'Mở rộng thanh điều hướng' : 'Thu gọn thanh điều hướng'}
              title={sidebarCollapsed ? 'Mở rộng sidebar' : 'Thu gọn sidebar'}
            >
              {sidebarCollapsed ? <ChevronRight size={16} /> : <ChevronLeft size={16} />}
            </button>

            {/* Breadcrumbs + Active Page Title */}
            <div className="min-w-0">
              <nav aria-label="Breadcrumb" className="hidden sm:flex items-center gap-1.5 text-[11px] font-medium text-stone-400">
                {breadcrumbs.map((crumb, idx) => (
                  <React.Fragment key={`${crumb.label}-${idx}`}>
                    {idx > 0 && <span aria-hidden="true">/</span>}
                    {crumb.to ? (
                      <Link to={crumb.to} className="hover:text-brand-700 transition-colors">
                        {crumb.label}
                      </Link>
                    ) : (
                      <span className="font-semibold text-stone-600">{crumb.label}</span>
                    )}
                  </React.Fragment>
                ))}
              </nav>
              <strong className="block truncate text-sm sm:text-[15px] font-extrabold text-stone-900 leading-tight">
                {activeNav?.label || 'Quản trị hệ thống'}
              </strong>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {pendingOrderCount > 0 && (
              <Link
                to="/admin/xac-nhan-don"
                className="inline-flex h-9 items-center gap-1.5 rounded-lg border border-amber-200 bg-amber-50 px-3 text-xs font-bold text-amber-800 transition-colors hover:bg-amber-100"
                title="Đơn hàng chờ xác nhận"
              >
                <span className="relative flex h-2 w-2" aria-hidden="true">
                  <span className="motion-safe:animate-ping absolute inline-flex h-full w-full rounded-full bg-amber-400 opacity-75" />
                  <span className="relative inline-flex h-2 w-2 rounded-full bg-amber-500" />
                </span>
                <span className="tabular-nums">{pendingOrderCount}</span>
                <span className="hidden sm:inline">chờ duyệt</span>
              </Link>
            )}

            <Link
              to="/"
              className="hidden sm:inline-flex h-9 items-center gap-1.5 rounded-lg border border-stone-200 bg-white px-3 text-xs font-semibold text-stone-700 transition-colors hover:border-brand-400 hover:text-brand-700"
            >
              <Store size={14} aria-hidden="true" />
              <span>Cửa hàng</span>
            </Link>

            <span className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-brand-50 px-3 text-xs font-bold text-brand-700 ring-1 ring-brand-200/80">
              <Shield size={13} aria-hidden="true" />
              <span>{adminName}</span>
            </span>
          </div>
        </header>

        <main className="flex-1 p-4 sm:p-6">
          <div className="mx-auto max-w-screen-2xl">
            <Outlet />
          </div>
        </main>
      </div>

      {toast && (
        <div
          role="status"
          aria-live="polite"
          className="fixed bottom-5 right-5 z-[1200] rounded-xl border border-stone-700 bg-stone-900 px-4 py-3 text-xs font-semibold text-white shadow-lg"
        >
          {toast}
        </div>
      )}

      <ConfirmDialog
        open={confirmLogout}
        title="Đăng xuất quản trị?"
        description={
          <>
            Bạn có chắc chắn muốn đăng xuất khỏi tài khoản <strong>{adminName}</strong> không?
          </>
        }
        confirmLabel="Đăng xuất"
        onConfirm={() => {
          setConfirmLogout(false);
          logoutAdmin();
          navigate('/admin/dang-nhap');
        }}
        onCancel={() => setConfirmLogout(false)}
      />
    </div>
  );
};
