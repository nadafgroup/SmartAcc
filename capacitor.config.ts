import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.accsmart.app',
  appName: 'BizNex ERP',
  webDir: 'dist/accsmart/browser',
  server: {
    androidScheme: 'https'
  }
};

export default config;
