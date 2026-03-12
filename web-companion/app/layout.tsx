import './globals.css'
import { BentoAppFrame } from '../components/bento-shell'

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>
        <BentoAppFrame>{children}</BentoAppFrame>
      </body>
    </html>
  )
}
