import { useEffect, useMemo, useState } from 'react';

const CHECKOUT_DURATION_SECONDS = 10 * 60;

function usePathname() {
  const [pathname, setPathname] = useState(window.location.pathname);

  useEffect(() => {
    const onPopState = () => setPathname(window.location.pathname);
    window.addEventListener('popstate', onPopState);
    return () => window.removeEventListener('popstate', onPopState);
  }, []);

  const navigate = (nextPath) => {
    window.history.pushState({}, '', nextPath);
    setPathname(nextPath);
  };

  return { pathname, navigate };
}

function formatTimer(totalSeconds) {
  const minutes = String(Math.floor(totalSeconds / 60)).padStart(2, '0');
  const seconds = String(totalSeconds % 60).padStart(2, '0');
  return `${minutes}:${seconds}`;
}

function LoginPage({ onLogin }) {
  return (
    <main className="mx-auto flex min-h-screen w-full max-w-2xl items-center justify-center p-6">
      <section className="w-full rounded-xl bg-white p-8 shadow-md">
        <h1 className="mb-6 text-3xl font-bold">Ticketing Platform</h1>
        <div className="space-y-4">
          <label className="block text-sm font-medium">
            Email
            <input aria-label="Email" type="email" className="mt-1 w-full rounded border p-2" defaultValue="user@test.com" />
          </label>
          <label className="block text-sm font-medium">
            Password
            <input aria-label="Password" type="password" className="mt-1 w-full rounded border p-2" defaultValue="StrongPassword123!" />
          </label>
          <button
            type="button"
            onClick={onLogin}
            className="w-full rounded bg-indigo-600 px-4 py-2 font-semibold text-white"
          >
            Sign in
          </button>
        </div>
      </section>
    </main>
  );
}

function WaitingRoom({ onReady }) {
  useEffect(() => {
    const id = setTimeout(onReady, 1000);
    return () => clearTimeout(id);
  }, [onReady]);

  return (
    <main className="mx-auto flex min-h-screen w-full max-w-2xl items-center justify-center p-6">
      <p className="rounded bg-amber-100 px-4 py-3 text-amber-800">Virtual Waiting Room</p>
    </main>
  );
}

function SeatsPage({ onProceed }) {
  return (
    <main className="mx-auto min-h-screen w-full max-w-3xl p-6">
      <h2 className="mb-4 text-2xl font-bold">Choose your seat</h2>
      <div className="mb-6 grid grid-cols-2 gap-4">
        <button type="button" className="rounded bg-emerald-500 px-4 py-3 text-white" aria-label="Seat A-01">
          Seat A-01
        </button>
        <button
          type="button"
          disabled
          className="rounded bg-red-500 px-4 py-3 text-white opacity-50"
          aria-label="Seat A-02"
        >
          Seat A-02
        </button>
      </div>
      <div role="alert" className="mb-6 rounded border border-red-500 bg-red-100 p-3 text-red-700">
        Seat A-02 is unavailable.
      </div>
      <button type="button" onClick={onProceed} className="rounded bg-blue-600 px-4 py-2 text-white">
        Proceed to checkout
      </button>
    </main>
  );
}

function CheckoutPage({ onExpired, onPay }) {
  const [remainingSeconds, setRemainingSeconds] = useState(CHECKOUT_DURATION_SECONDS);

  useEffect(() => {
    const expirationId = setTimeout(() => {
      setRemainingSeconds(0);
      onExpired();
    }, CHECKOUT_DURATION_SECONDS * 1000);

    const intervalId = setInterval(() => {
      setRemainingSeconds((prev) => {
        if (prev <= 1) {
          clearInterval(intervalId);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);

    return () => {
      clearTimeout(expirationId);
      clearInterval(intervalId);
    };
  }, [onExpired]);

  const timerLabel = useMemo(() => formatTimer(remainingSeconds), [remainingSeconds]);

  return (
    <main className="mx-auto min-h-screen w-full max-w-2xl p-6">
      <h2 className="mb-2 text-2xl font-bold">Checkout</h2>
      <p className="mb-6 text-lg font-semibold">{timerLabel}</p>
      <div className="space-y-4">
        <label className="block text-sm font-medium">
          Card Number
          <input aria-label="Card Number" className="mt-1 w-full rounded border p-2" defaultValue="4111111111111111" />
        </label>
        <label className="block text-sm font-medium">
          Card Holder
          <input aria-label="Card Holder" className="mt-1 w-full rounded border p-2" defaultValue="Test User" />
        </label>
        <label className="block text-sm font-medium">
          Expiry
          <input aria-label="Expiry" className="mt-1 w-full rounded border p-2" defaultValue="12/30" />
        </label>
        <label className="block text-sm font-medium">
          CVV
          <input aria-label="CVV" className="mt-1 w-full rounded border p-2" defaultValue="123" />
        </label>
        <button type="button" onClick={onPay} className="rounded bg-emerald-600 px-4 py-2 text-white">
          Pay now
        </button>
      </div>
    </main>
  );
}

function SuccessPage() {
  return (
    <main className="mx-auto flex min-h-screen w-full max-w-2xl flex-col items-center justify-center gap-3 p-6">
      <h2 className="text-3xl font-bold">TICKET_ISSUED</h2>
      <div aria-label="QR Code" className="h-40 w-40 rounded bg-black" />
    </main>
  );
}

export default function App() {
  const { pathname, navigate } = usePathname();
  const [waiting, setWaiting] = useState(false);

  if (pathname === '/' && waiting) {
    return (
      <WaitingRoom
        onReady={() => {
          setWaiting(false);
          navigate('/seats');
        }}
      />
    );
  }

  if (pathname === '/seats') {
    return <SeatsPage onProceed={() => navigate('/checkout')} />;
  }

  if (pathname === '/checkout') {
    return <CheckoutPage onExpired={() => navigate('/')} onPay={() => navigate('/success')} />;
  }

  if (pathname === '/success') {
    return <SuccessPage />;
  }

  return <LoginPage onLogin={() => setWaiting(true)} />;
}
