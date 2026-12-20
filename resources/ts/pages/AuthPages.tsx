import React, { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { ArrowLeft, ArrowRight, CheckCircle2, KeyRound, ShieldCheck, Smartphone } from 'lucide-react';
import { useStore } from '../context/StoreContext';

export const LoginPage: React.FC = () => {
  const { requestOtp, verifyOtp, settings } = useStore();
  const navigate = useNavigate();
  const location = useLocation();
  const from =
    (location.state as { from?: string } | null)?.from ||
    '/thong-tin-khach-hang/thong-tin-ca-nhan';

  const [phone, setPhone] = useState('');
  const [otp, setOtp] = useState('');
  const [step, setStep] = useState<'phone' | 'otp'>('phone');
  const [error, setError] = useState('');

  if (!settings.otpEnabled) {
    return (
      <div className="card mx-auto my-8 max-w-md p-6">
        <h1 className="text-lg font-bold">Đăng nhập bằng OTP chưa được bật</h1>
        <p className="my-4">Bạn vẫn có thể mua hàng, thanh toán khi nhận hàng và tra cứu đơn bằng số điện thoại.</p>
        <div className="flex flex-wrap gap-3">
          <Link className="btn btn-primary" to="/">Xem sản phẩm</Link>
          <Link className="btn btn-outline" to="/tra-cuu-don-hang">Tra cứu đơn</Link>
        </div>
        <Link className="mt-5 block text-sm underline" to="/admin/dang-nhap">Đăng nhập quản trị</Link>
      </div>
    );
  }

  const handleRequestOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    const res = await requestOtp(phone);
    if (!res.ok) {
      setError(res.error ?? 'Không thể gửi mã OTP');
      return;
    }
    setStep('otp');
  };

  const handleVerifyOtp = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    const res = await verifyOtp(phone, otp);
    if (!res.ok) {
      setError(res.error ?? 'Xác thực OTP thất bại');
      return;
    }
    navigate(from, { replace: true });
  };

  return (
    <div className="mx-auto my-4 w-full max-w-md">
      <div className="overflow-hidden rounded-2xl border border-stone-200/90 bg-white shadow-sm">
        {/* Top Accent Header */}
        <div className="border-b border-stone-100 bg-stone-50/80 px-6 py-5">
          <div className="flex items-center gap-3.5">
            <div className="inline-flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-600 text-white">
              {step === 'phone' ? <Smartphone size={20} /> : <KeyRound size={20} />}
            </div>
            <div>
              <div className="text-[11px] font-bold uppercase tracking-wider text-brand-600">
                Tài khoản thành viên DT Food
              </div>
              <h1 className="mt-0.5 text-lg font-extrabold text-stone-900">
                Đăng nhập bằng SĐT / OTP
              </h1>
            </div>
          </div>

          {/* 2-Step Pill Progress */}
          <div className="mt-4 grid grid-cols-2 gap-2">
            <div
              className={`flex items-center gap-2 rounded-xl px-3 py-1.5 text-xs font-bold ${
                step === 'phone'
                  ? 'bg-brand-50 text-brand-700 ring-1 ring-brand-200'
                  : 'bg-white text-brand-700 border border-stone-200'
              }`}
            >
              <CheckCircle2 size={14} className="shrink-0" />
              <span>1. Số điện thoại</span>
            </div>
            <div
              className={`flex items-center gap-2 rounded-xl px-3 py-1.5 text-xs font-bold ${
                step === 'otp'
                  ? 'bg-brand-50 text-brand-700 ring-1 ring-brand-200'
                  : 'bg-white text-stone-400 border border-stone-200'
              }`}
            >
              <KeyRound size={14} className="shrink-0" />
              <span>2. Mã xác thực OTP</span>
            </div>
          </div>
        </div>

        <div className="p-6">
          {error && (
            <div
              role="alert"
              className="mb-4 rounded-xl border border-red-200 bg-red-50 px-3.5 py-2.5 text-xs font-semibold text-red-700"
            >
              {error}
            </div>
          )}

          {step === 'phone' ? (
            <form onSubmit={handleRequestOtp} className="space-y-4">
              <div>
                <label className="mb-1.5 block text-xs font-bold text-stone-700">
                  Số điện thoại di động (10 chữ số)
                </label>
                <input
                  type="tel"
                  required
                  maxLength={10}
                  inputMode="numeric"
                  className="h-11 w-full rounded-xl border border-stone-300 bg-white px-3.5 text-sm font-medium text-stone-900 placeholder:text-stone-400 focus:border-brand-600 focus:outline-none focus:ring-2 focus:ring-brand-500/20"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value.replace(/[^0-9]/g, ''))}
                  placeholder="VD: 0908111222"
                />
              </div>

              <button
                type="submit"
                className="inline-flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-brand-600 px-4 text-sm font-bold text-white transition-colors hover:bg-brand-700"
              >
                <span>Nhận mã OTP xác thực</span>
                <ArrowRight size={16} />
              </button>
            </form>
          ) : (
            <form onSubmit={handleVerifyOtp} className="space-y-4">
              <div className="rounded-xl border border-brand-200 bg-brand-50/80 px-4 py-3 text-xs text-brand-800">
                <div>
                  Đã gửi mã OTP tới số <strong className="font-bold">{phone}</strong>.
                </div>
              </div>

              <div>
                <label className="mb-1.5 block text-xs font-bold text-stone-700">
                  Nhập mã OTP (6 chữ số)
                </label>
                <input
                  type="text"
                  required
                  maxLength={6}
                  inputMode="numeric"
                  className="h-11 w-full rounded-xl border border-stone-300 bg-white px-3.5 text-center font-mono text-base font-bold tracking-[0.35em] text-stone-900 placeholder:font-sans placeholder:text-sm placeholder:font-normal placeholder:tracking-normal placeholder:text-stone-400 focus:border-brand-600 focus:outline-none focus:ring-2 focus:ring-brand-500/20"
                  value={otp}
                  onChange={(e) => setOtp(e.target.value.replace(/[^0-9]/g, ''))}
                  placeholder="Nhập 6 số OTP..."
                />
              </div>

              <div className="flex gap-2.5">
                <button
                  type="button"
                  className="inline-flex h-11 items-center justify-center gap-1.5 rounded-xl border border-stone-300 bg-white px-3.5 text-xs font-bold text-stone-700 transition-colors hover:bg-stone-50"
                  onClick={() => {
                    setStep('phone');
                    setOtp('');
                    setError('');
                  }}
                >
                  <ArrowLeft size={14} />
                  <span>Đổi SĐT</span>
                </button>
                <button
                  type="submit"
                  className="inline-flex h-11 flex-1 items-center justify-center rounded-xl bg-brand-600 px-4 text-sm font-bold text-white transition-colors hover:bg-brand-700"
                >
                  Xác nhận &amp; Đăng nhập
                </button>
              </div>
            </form>
          )}

          <p className="mt-4 text-sm text-stone-600">Bạn có thể đặt hàng và tra cứu đơn mà không cần đăng nhập.</p>

          <div className="mt-5 border-t border-stone-100 pt-4 text-center text-xs text-stone-500">
            Dành cho nhân sự vận hành:{' '}
            <Link to="/admin/dang-nhap" className="font-bold text-brand-600 hover:text-brand-700 hover:underline">
              Đăng nhập Cổng Quản trị →
            </Link>
          </div>
        </div>
      </div>
    </div>
  );
};

export const RegisterPage: React.FC = () => <LoginPage />;
export const ForgotPasswordPage: React.FC = () => <LoginPage />;
