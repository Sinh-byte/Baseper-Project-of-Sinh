# frozen_string_literal: true

# Bell-shaped hill: y peaks at x=50 (top of hill), zero at x=0 and x=100.
# x and y are expressed in 0–100 (percent along width / height of the curve).
module HillCurve
  module_function

  def y_at(x)
    xf = [[x.to_f, 0.0].max, 100.0].min
    xn = xf / 100.0
    (Math.sin(Math::PI * xn)**2 * 100).round(2)
  end

  # SVG path d= for a symmetric hill inside [pad, width - pad] x [pad, height - pad]
  def svg_path_d(width: 200, height: 64, pad: 6)
    steps = 48
    (0..steps).map do |i|
      t = i.to_f / steps
      x_pct = t * 100.0
      y_pct = y_at(x_pct)
      px = pad + t * (width - 2 * pad)
      py = height - pad - (y_pct / 100.0) * (height - 2 * pad)
      "#{i.zero? ? 'M' : 'L'} #{px.round(2)} #{py.round(2)}"
    end.join(" ")
  end
end
