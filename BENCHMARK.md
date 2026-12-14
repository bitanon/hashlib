## 🚀 Benchmarks

### Libraries

- **Hashlib** : https://pub.dev/packages/hashlib
- **Crypto** : https://pub.dev/packages/crypto
- **PointyCastle** : https://pub.dev/packages/pointycastle
- **Hash** : https://pub.dev/packages/hash
- **Cryptography** : https://pub.dev/packages/cryptography
- **SHA3** : https://pub.dev/packages/sha3
- **xxh3** : https://pub.dev/packages/xxh3
- **Archive** : https://pub.dev/packages/archive
- **Argon2** : https://pub.dev/packages/argon2
- **Bcrypt** : https://pub.dev/packages/bcrypt
- **OTP** : https://pub.dev/packages/otp
- **UUID** : https://pub.dev/packages/uuid

> The other libraries skip the `strong` key derivation level: one derivation takes seconds and up to 2 GB.

### Hash Functions

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>2MB message</th>
    <th>1KB message</th>
    <th>10B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="4">MD5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.61 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.67 Gbps</b> ±5.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>466 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.81 Gbps ±2.9% &#128315;1.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.41 Gbps ±4% &#128315;1.66x</small></td>
    <td><code>████████████░░░░</code> <br> <small>360 Mbps ±2% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>397 Mbps ±2.2% &#128315;16.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>516 Mbps ±2.4% &#128315;10.99x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.23 Mbps ±1.7% &#128315;7.26x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>729 Mbps ±1.7% &#128315;9.06x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>680 Mbps ±1.8% &#128315;8.34x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>103 Mbps ±2.2% &#128315;4.52x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.59 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.18 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>113 Mbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.79 Gbps ±2.9% &#128315;1.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.74 Gbps ±3.4% &#128315;1.53x</small></td>
    <td><code>██████████████░░</code> <br> <small>96.47 Mbps ±2.9% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>394 Mbps ±1.9% &#128315;16.7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>415 Mbps ±2.6% &#128315;10.06x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.77 Mbps ±1.6% &#128315;7.17x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.21 Gbps</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.02 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>214 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.39 Gbps ±2.5% &#128315;1.6x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.28 Gbps ±2.4% &#128315;1.57x</small></td>
    <td><code>████████████░░░░</code> <br> <small>167 Mbps ±2% &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>446 Mbps ±2.7% &#128315;4.96x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>405 Mbps ±2.6% &#128315;4.98x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>45.15 Mbps ±2.7% &#128315;4.75x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>275 Mbps ±3.2% &#128315;8.03x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>316 Mbps ±2.9% &#128315;6.38x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>41.55 Mbps ±1.7% &#128315;5.16x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.39 Gbps ±2.2% &#128315;1.59x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>1.28 Gbps ±2.6% &#128315;1.58x</small></td>
    <td><code>████████████░░░░</code> <br> <small>166 Mbps ±1.7% &#128315;1.29x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±4.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>35.76 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.39 Gbps ±2.7% &#128315;1.6x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>907 Mbps ±4.5% &#128315;1.51x</small></td>
    <td><code>████████████░░░░</code> <br> <small>26.59 Mbps ±2.6% &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.39 Gbps ±2.5% &#128315;1.6x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>805 Mbps ±2.5% &#128315;1.71x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>18.73 Mbps ±2.5% &#128315;1.91x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.52 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>168 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>1.42 Gbps ±2.2% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.3 Gbps ±2.6% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>152 Mbps ±2% &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>165 Mbps ±2.1% &#128315;10.07x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>175 Mbps ±2.4% &#128315;8.7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.87 Mbps ±2% &#128315;6.76x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>202 Mbps ±3% &#128315;8.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>187 Mbps ±3.2% &#128315;8.15x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>26.15 Mbps ±3.3% &#128315;6.43x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>767 Mbps ±2.1% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>722 Mbps ±2.7% &#128315;2.11x</small></td>
    <td><code>████████████░░░░</code> <br> <small>126 Mbps ±2.3% &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.51 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>166 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>1.42 Gbps ±1.9% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.29 Gbps ±2.7% &#128315;1.17x</small></td>
    <td><code>███████████████░</code> <br> <small>151 Mbps ±2.3% &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>165 Mbps ±2.2% &#128315;10.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>173 Mbps ±3% &#128315;8.76x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.11 Mbps ±1.9% &#128315;6.62x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±2.8% &#128315;8.26x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>187 Mbps ±2.8% &#128315;8.09x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.19 Mbps ±3.1% &#128315;6.34x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>767 Mbps ±2% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>724 Mbps ±2.3% &#128315;2.09x</small></td>
    <td><code>████████████░░░░</code> <br> <small>127 Mbps ±2.6% &#128315;1.31x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.05 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.83 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>1.42 Gbps ±2.1% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>914 Mbps ±3.6% &#128315;1.14x</small></td>
    <td><code>███████████████░</code> <br> <small>25.64 Mbps ±2.6% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>731 Mbps ±2.1% &#128315;2.28x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>507 Mbps ±2% &#128315;2.06x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.82 Mbps ±4.2% &#128315;1.88x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>124 Mbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±2% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±3.1% &#128315;1.27x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±1.7% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>137 Mbps ±2.7% &#128315;19.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>155 Mbps ±2.6% &#128315;13.94x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.39 Mbps ±2.6% &#128315;9.97x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.06 Mbps ±1.7% &#128315;58.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.72 Mbps ±1.6% &#128315;54.24x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.37 Mbps ±1.7% &#128315;36.66x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±2% &#128315;1.28x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±3.2% &#128315;1.27x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±2% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.16 Gbps</b> ±4.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>124 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±2.1% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±4% &#128315;1.28x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±2.2% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>137 Mbps ±2.7% &#128315;19.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>156 Mbps ±4.1% &#128315;13.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.4 Mbps ±2.7% &#128315;9.97x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.1 Mbps ±1.7% &#128315;58.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.71 Mbps ±1.8% &#128315;54.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.34 Mbps ±2.3% &#128315;37x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±1.9% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±3.4% &#128315;1.27x</small></td>
    <td><code>█████████████░░░</code> <br> <small>103 Mbps ±3% &#128315;1.2x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.61 Gbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.44 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>2.03 Gbps ±2.8% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.21 Gbps ±2.5% &#128315;1.19x</small></td>
    <td><code>███████████████░</code> <br> <small>29.45 Mbps ±3.2% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>2.03 Gbps ±2.6% &#128315;1.29x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>801 Mbps ±5.3% &#128315;1.81x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>12.61 Mbps ±3% &#128315;2.49x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.17 Gbps</b> ±4.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>127 Mbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±2% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.71 Gbps ±3.6% &#128315;1.27x</small></td>
    <td><code>██████████████░░</code> <br> <small>108 Mbps ±1.7% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.08 Mbps ±1.5% &#128315;58.21x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.88 Mbps ±1.6% &#128315;60.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.72 Mbps ±1.5% &#128315;73.64x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.17 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>2.04 Gbps ±1.9% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±3.7% &#128315;1.27x</small></td>
    <td><code>██████████████░░</code> <br> <small>107 Mbps ±1.6% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.93 Mbps ±1.4% &#128315;58.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.77 Mbps ±1.7% &#128315;60.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.72 Mbps ±1.6% &#128315;73.35x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.34 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.95 Mbps ±4.8% &#128315;86.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.12 Mbps ±2.4% &#128315;84.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.7% &#128315;77.59x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>198 Mbps ±2.6% &#128315;11.83x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>181 Mbps ±2.1% &#128315;11.26x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.45 Mbps ±3.8% &#128315;7.48x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>144 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.86 Mbps ±2.7% &#128315;85.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.3 Mbps ±2.4% &#128315;84.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.1% &#128315;77.08x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>191 Mbps ±1.8% &#128315;11.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>182 Mbps ±1.4% &#128315;11.3x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.44 Mbps ±4.4% &#128315;7.41x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.78 Mbps ±2.8% &#128315;87.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.5 Mbps ±2.9% &#128315;85.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.2% &#128315;77.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±1.7% &#128315;10.72x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>158 Mbps ±2.4% &#128315;10.55x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.45 Mbps ±3.8% &#128315;7.49x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.21 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.7 Mbps ±2.1% &#128315;88.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.03 Mbps ±2% &#128315;87.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±1.7% &#128315;77.58x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>124 Mbps ±1.7% &#128315;9.75x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>119 Mbps ±1.4% &#128315;9.58x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.7 Mbps ±3.4% &#128315;7.4x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.72 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.31 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.96 Mbps ±3% &#128315;85.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.72 Mbps ±2.2% &#128315;83.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.3% &#128315;72.42x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>218 Mbps ±1.2% &#128315;12.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>199 Mbps ±1.6% &#128315;11.57x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.36 Mbps ±3.8% &#128315;7.04x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.24 Gbps</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.02 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.94 Mbps ±2.4% &#128315;86.28x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.35 Mbps ±2.7% &#128315;82.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.9% &#128315;67.02x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>193 Mbps ±1.5% &#128315;11.58x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±1.9% &#128315;11.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.24 Mbps ±4% &#128315;6.55x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>144 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.36 Mbps ±3.6% &#128315;86.16x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.36 Mbps ±2.5% &#128315;84.23x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.4% &#128315;76.27x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>199 Mbps ±1.7% &#128315;11.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±1.9% &#128315;11.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.5 Mbps ±3.5% &#128315;7.37x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.23 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.74 Mbps ±2.4% &#128315;86.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.39 Mbps ±2.3% &#128315;84.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2% &#128315;77.73x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>193 Mbps ±1.5% &#128315;11.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±1.7% &#128315;11.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.47 Mbps ±3.1% &#128315;7.51x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.72 Gbps</b> ±6.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.63 Gbps</b> ±11.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.95 Mbps ±23.1% &#128315;90.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.71 Mbps ±14.6% &#128315;87.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±3.4% &#128315;77.63x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps ±24.3% &#128315;10.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>152 Mbps ±14% &#128315;10.69x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.35 Mbps ±4.5% &#128315;7.53x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.15 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.72 Mbps ±2.1% &#128315;88.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.99 Mbps ±1.9% &#128315;88.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±1.9% &#128315;77.4x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>125 Mbps ±2% &#128315;9.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>119 Mbps ±1.9% &#128315;9.59x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.51 Mbps ±3.3% &#128315;7.47x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.61 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>248 Mbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>431 Mbps ±2.3% &#128315;6.07x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>404 Mbps ±2.2% &#128315;5.85x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>63.04 Mbps ±2.4% &#128315;3.94x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>769 Mbps</b> ±5.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>726 Mbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>97.92 Mbps</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>222 Mbps ±5% &#128315;3.46x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>245 Mbps ±2.6% &#128315;2.97x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>35.12 Mbps ±2.2% &#128315;2.79x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>231 Mbps ±5.6% &#128315;3.33x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>218 Mbps ±2.9% &#128315;3.33x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>32.98 Mbps ±4.1% &#128315;2.97x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.02 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.65 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>253 Mbps</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>428 Mbps ±2.1% &#128315;7.06x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>400 Mbps ±2.3% &#128315;6.61x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>61.67 Mbps ±2.3% &#128315;4.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>773 Mbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>716 Mbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>93.19 Mbps</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>230 Mbps ±2.2% &#128315;3.37x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>215 Mbps ±2.3% &#128315;3.33x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>32.73 Mbps ±3.6% &#128315;2.85x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.41 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>217 Mbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.17 Gbps ±0.3% &#128315;2.05x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.15 Gbps ±2% &#128315;2x</small></td>
    <td><code>█████████████░░░</code> <br> <small>177 Mbps ±0.8% &#128315;1.23x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.14 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.68 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>187 Mbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>106 Mbps ±2.4% &#128315;48.47x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>105 Mbps ±2.3% &#128315;44.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.71 Mbps ±2.7% &#128315;24.19x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.52 Gbps ±1.3% &#128315;3.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.48 Gbps ±0.6% &#128315;3.15x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>111 Mbps ±2.2% &#128315;1.68x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.54 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.4 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>139 Mbps</b> ±4.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.73 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.86 Gbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>475 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.44 Gbps ±2.3% &#128315;4.67x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.4 Gbps ±1.9% &#128315;4.2x</small></td>
    <td><code>████████████░░░░</code> <br> <small>367 Mbps ±1.6% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>594 Mbps ±0.5% &#128315;11.32x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>577 Mbps ±0.7% &#128315;10.15x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>134 Mbps ±1.1% &#128315;3.54x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.33 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.59 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.38 Gbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.19 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.18 Gbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>80.3 Gbps</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.05 Gbps</b> ±4.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.19 Gbps</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>26.38 Gbps ±0.6% &#128315;3.04x</small></td>
    <td><code>████████████░░░░</code> <br> <small>22.66 Gbps ±2.3% &#128315;1.37x</small></td>
    <td><code>██████████████░░</code> <br> <small>5.53 Gbps ±3.9% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>80.28 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.91 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.2 Gbps</b> ±4.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>70.28 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>38.74 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±4.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>937 Mbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>175 Mbps ±3% &#128315;5.84x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±3.1% &#128315;5.61x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.24 Mbps ±2.6% &#128315;4.58x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>592 Mbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>493 Mbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.23 Mbps</b> ±3.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>592 Mbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>490 Mbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.92 Mbps</b> ±4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.28 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>137 Mbps</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>70.04 Mbps ±2% &#128315;18.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>64.44 Mbps ±3.2% &#128315;18.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>9.14 Mbps ±3% &#128315;14.97x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>91.16 Mbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>88.14 Mbps</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.48 Mbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>525 Kbps ±7.8% &#128315;173.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>55.09 Mbps ±3.2% &#128315;1.6x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>19.87 Mbps ±2.8% &#128315;1.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.43 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.85 Gbps</b> ±3.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>344 Mbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>828 Mbps ±1.8% &#128315;5.35x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>770 Mbps ±2% &#128315;5.01x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>116 Mbps ±1.7% &#128315;2.98x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.94 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.87 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.5 Gbps</b> ±5.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>45.38 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.73 Gbps</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.78 Gbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>█████████████░░░</code> <br> <small>36.98 Gbps ±2.6% &#128315;1.23x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>22.95 Gbps ±2.8% &#128315;1.6x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>5.66 Gbps ±2.8% &#128315;1.55x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>25.52 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.83 Gbps</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.62 Gbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>██████████░░░░░░</code> <br> <small>16.63 Gbps ±2.5% &#128315;1.53x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>16.56 Gbps ±2.6% &#128315;1.5x</small></td>
    <td><code>███████████████░</code> <br> <small>7.86 Gbps ±1.2% &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>35.2 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>34.6 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.89 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>24.01 Gbps ±2.2% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>23.9 Gbps ±1.8% &#128315;1.45x</small></td>
    <td><code>████████████░░░░</code> <br> <small>9.21 Gbps ±2.1% &#128315;1.29x</small></td>
  </tr>
</tbody>
</table>

### Key Expansion

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>32B key</th>
    <th>256B key</th>
    <th>7.97KB key</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HKDF-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>53.38 Mbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>175 Mbps</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>252 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>9.02 Mbps ±1.6% &#128315;5.92x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.51 Mbps ±2.1% &#128315;8.96x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.3 Mbps ±2.1% &#128315;10.82x</small></td>
  </tr>
</tbody>
</table>

### One-Time Passwords and UUIDs

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>Per second</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>607.78K ops/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>289.09K ops/s ±2.6% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>610.77K ops/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>286.38K ops/s ±2.3% &#128315;2.13x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19.72M ops/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>9.02M ops/s ±1.2% &#128315;2.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.41M ops/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████████████░</code> <br> <small>3.3M ops/s ±1.4% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.43M ops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>407.15K ops/s ±2.6% &#128315;3.5x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19.48M ops/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.85M ops/s ±0.7% &#128315;5.05x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.88M ops/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.87M ops/s ±2.9% &#128315;2.07x</small></td>
  </tr>
</tbody>
</table>

### Key Derivators

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>little</th>
    <th>moderate</th>
    <th>good</th>
    <th>strong</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">scrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>941.98 us</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.74 ms</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>60.8 ms</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.99 s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.29 ms ±2.6% &#128315;2.43x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>23.41 ms ±2.4% &#128315;2.18x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>118.85 ms ±2.1% &#128315;1.95x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.48 ms</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.58 ms</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>184.5 ms</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 s</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.01 ms ±2.6% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.58 ms ±2.5% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>248.18 ms ±2.4% &#128315;1.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>471.96 us</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.6 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>92.94 ms</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.11 s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.13 ms ±1.6% &#128315;4.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>63.68 ms ±1.9% &#128315;11.38x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.06 s ±1.9% &#128315;11.41x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>665.49 us ±1.6% &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.82 ms ±1.8% &#128315;3.54x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>333.76 ms ±2.2% &#128315;3.59x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.11 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.5 ms</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174.01 ms</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2 ms</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.32 ms</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>172.65 ms</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.45 ms</b> ±3.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>172.89 ms</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.2 s</b> ±6.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.37 ms ±1.8% &#128315;5.16x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>42.83 ms ±2.6% &#128315;3.18x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>523.7 ms ±2.4% &#128315;3.03x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>4.47 ms ±1.2% &#128315;2.22x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>31.64 ms ±1.9% &#128315;2.35x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>398.12 ms ±3.2% &#128315;2.3x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
