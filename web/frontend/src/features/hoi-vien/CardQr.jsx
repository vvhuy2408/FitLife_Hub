import React, { useEffect, useState } from 'react'
import QRCode from 'qrcode'

export default function CardQr({ card }) {
  const [image, setImage] = useState(null)
  useEffect(() => {
    let cancelled = false
    setImage(null)
    QRCode.toDataURL(card.MaQR, { width: 180, margin: 4, errorCorrectionLevel: 'M' })
      .then(src => { if (!cancelled) setImage({ code: card.MaQR, src }) })
      .catch(() => {})
    return () => { cancelled = true }
  }, [card.MaQR])
  return image?.code === card.MaQR
    ? <img src={image.src} alt={`Mã QR thẻ ${card.MaThe}`} width="180" height="180" className="rounded-lg border border-slate-200 bg-white" />
    : <p className="text-xs text-slate-500">Mã check-in: {card.MaQR}</p>
}
