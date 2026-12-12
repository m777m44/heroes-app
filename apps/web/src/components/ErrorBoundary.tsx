import React from 'react';
interface State { hasError: boolean }
export class ErrorBoundary extends React.Component<{ children: React.ReactNode }, State> {
  state: State = { hasError: false };
  static getDerivedStateFromError() { return { hasError: true }; }
  componentDidCatch(error: Error, info: React.ErrorInfo) { console.error(error, info); }
  render() {
    return this.state.hasError ? <div>حدث خطأ غير متوقع. <button onClick={() => this.setState({ hasError: false })}>إعادة المحاولة</button></div> : this.props.children;
  }
}