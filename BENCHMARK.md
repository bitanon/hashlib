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
    <td><code>████████████████</code> <br> <small><b>6.74 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.65 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>454 Mbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.9 Gbps ±0.8% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.43 Gbps ±2.9% &#128315;1.65x</small></td>
    <td><code>█████████████░░░</code> <br> <small>362 Mbps ±1.7% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>404 Mbps ±0.9% &#128315;16.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>522 Mbps ±2.2% &#128315;10.81x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.33 Mbps ±3.9% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>742 Mbps ±2.6% &#128315;9.09x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>690 Mbps ±2.8% &#128315;8.19x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>104 Mbps ±2.6% &#128315;4.38x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.75 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.21 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>116 Mbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.89 Gbps ±0.7% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.74 Gbps ±2.1% &#128315;1.53x</small></td>
    <td><code>█████████████░░░</code> <br> <small>97.5 Mbps ±2.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>405 Mbps ±1.4% &#128315;16.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>420 Mbps ±1.8% &#128315;10.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.1 Mbps ±2.8% &#128315;7.2x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.98 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.78 Gbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>199 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.2% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.32 Gbps ±1.3% &#128315;1.35x</small></td>
    <td><code>██████████████░░</code> <br> <small>168 Mbps ±2.9% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>445 Mbps ±2.1% &#128315;4.45x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>405 Mbps ±2.3% &#128315;4.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>45.84 Mbps ±2.4% &#128315;4.34x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>282 Mbps ±1.2% &#128315;7.02x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>322 Mbps ±2.3% &#128315;5.54x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.23 Mbps ±3.9% &#128315;4.71x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.44 Gbps ±0.4% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±1.4% &#128315;1.36x</small></td>
    <td><code>█████████████░░░</code> <br> <small>167 Mbps ±2.7% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.98 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.2 Gbps</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.38 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.5% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>911 Mbps ±3.3% &#128315;1.32x</small></td>
    <td><code>█████████████░░░</code> <br> <small>26.72 Mbps ±2.5% &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>1.43 Gbps ±0.5% &#128315;1.38x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>807 Mbps ±2% &#128315;1.49x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>18.73 Mbps ±2.1% &#128315;1.73x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>166 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±0.4% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.32 Gbps ±1.9% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>153 Mbps ±2.3% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.8% &#128315;9.41x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>172 Mbps ±3.1% &#128315;8.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25 Mbps ±2.4% &#128315;6.65x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>205 Mbps ±1.8% &#128315;7.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±1.9% &#128315;7.56x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.62 Mbps ±2.2% &#128315;6.24x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>798 Mbps ±0.5% &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>750 Mbps ±0.4% &#128315;1.92x</small></td>
    <td><code>████████████░░░░</code> <br> <small>127 Mbps ±2% &#128315;1.31x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.57 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±0.5% &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 Gbps ±1.5% &#128315;1.08x</small></td>
    <td><code>███████████████░</code> <br> <small>156 Mbps ±3% &#128315;1.06x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>167 Mbps ±0.6% &#128315;9.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>172 Mbps ±2.6% &#128315;8.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.14 Mbps ±2.7% &#128315;6.56x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>206 Mbps ±2% &#128315;7.62x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±1.9% &#128315;7.57x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.6 Mbps ±2.4% &#128315;6.2x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>798 Mbps ±0.3% &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>754 Mbps ±0.3% &#128315;1.91x</small></td>
    <td><code>████████████░░░░</code> <br> <small>125 Mbps ±2.6% &#128315;1.32x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.56 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>971 Mbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.33 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.47 Gbps ±1.2% &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>918 Mbps ±3.4% &#128315;1.06x</small></td>
    <td><code>████████████████</code> <br> <small>25.93 Mbps ±2.4% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>756 Mbps ±1.8% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>514 Mbps ±0.8% &#128315;1.89x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.85 Mbps ±3.1% &#128315;1.77x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.8% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±2.1% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±0.5% &#128315;18.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps ±2.7% &#128315;13.61x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.26 Mbps ±2.4% &#128315;9.71x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45 Mbps ±3% &#128315;56.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.29 Mbps ±3% &#128315;51.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.31 Mbps ±3.2% &#128315;35.97x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.3% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±2.2% &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.4% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±2% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>136 Mbps ±0.3% &#128315;18.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>150 Mbps ±3.1% &#128315;13.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.22 Mbps ±2.8% &#128315;9.62x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.08 Mbps ±3.1% &#128315;55.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.18 Mbps ±3.2% &#128315;51.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.32 Mbps ±3% &#128315;35.46x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.6% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.8% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.9% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.17 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.21 Gbps ±1.7% &#128315;1.13x</small></td>
    <td><code>████████████████</code> <br> <small>29.68 Mbps ±2.1% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.2% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>846 Mbps ±11.8% &#128315;1.62x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>14.38 Mbps ±19% &#128315;2.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.53 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.6% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>108 Mbps ±1.8% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.08 Mbps ±2.6% &#128315;56.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.54 Mbps ±2.9% &#128315;57.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 Mbps ±2.5% &#128315;70.87x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.9% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>108 Mbps ±2% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>45.03 Mbps ±3.2% &#128315;56.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.51 Mbps ±2.9% &#128315;56.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 Mbps ±2.8% &#128315;70.79x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.23 Mbps ±2.7% &#128315;86.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.26 Mbps ±2.2% &#128315;85.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.5% &#128315;75.82x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.3% &#128315;11.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.2% &#128315;11.18x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.51 Mbps ±4.2% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.24 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>144 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.76 Mbps ±2.7% &#128315;87.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.3 Mbps ±2.1% &#128315;85.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.6% &#128315;76.36x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.3% &#128315;11.59x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.5% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.66 Mbps ±3.4% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.74 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.67 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.67 Mbps ±2.7% &#128315;88.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.42 Mbps ±2.4% &#128315;86.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.2% &#128315;76.09x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.2% &#128315;10.64x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;10.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.83 Mbps ±3% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.6 Mbps ±2.8% &#128315;89.52x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.97 Mbps ±2.5% &#128315;87.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.1% &#128315;76.06x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>126 Mbps ±0.3% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.3% &#128315;9.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.96 Mbps ±2.9% &#128315;7.15x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.73 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.3 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>136 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.73 Mbps ±2.7% &#128315;86.04x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.53 Mbps ±2.7% &#128315;83.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.8% &#128315;72.64x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>218 Mbps ±0.7% &#128315;12.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.6% &#128315;11.5x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.63 Mbps ±3.3% &#128315;6.93x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.63 Mbps ±3.7% &#128315;86.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.17 Mbps ±2.9% &#128315;82.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.8% &#128315;67.08x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>192 Mbps ±2.5% &#128315;11.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>183 Mbps ±2.4% &#128315;10.91x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.58 Mbps ±3.2% &#128315;6.43x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.35 Gbps</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.1 Mbps ±4% &#128315;86.78x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.19 Mbps ±3% &#128315;84.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±3.2% &#128315;76.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>200 Mbps ±0.5% &#128315;11.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>184 Mbps ±1% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.47 Mbps ±4.4% &#128315;7.29x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.23 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.54 Mbps ±3.4% &#128315;87.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.15 Mbps ±2.8% &#128315;85.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.8% &#128315;75.76x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>193 Mbps ±0.6% &#128315;11.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.7% &#128315;11.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.53 Mbps ±4.7% &#128315;7.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.73 Gbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.68 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.61 Mbps ±3.8% &#128315;88.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.38 Mbps ±2.7% &#128315;86.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.88 Mbps ±2.4% &#128315;76.3x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>163 Mbps ±1.2% &#128315;10.62x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.6% &#128315;10.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.58 Mbps ±3.3% &#128315;7.32x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 Mbps</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.52 Mbps ±3% &#128315;90.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.91 Mbps ±3.3% &#128315;88.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.87 Mbps ±2.2% &#128315;76.29x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>126 Mbps ±0.5% &#128315;9.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.6% &#128315;9.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.86 Mbps ±2.8% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>251 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>434 Mbps ±2.5% &#128315;6.04x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>406 Mbps ±2.5% &#128315;5.83x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>63.88 Mbps ±2.6% &#128315;3.93x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>782 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>729 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>98.62 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>226 Mbps ±0.9% &#128315;3.46x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>246 Mbps ±2.1% &#128315;2.97x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>35.22 Mbps ±2.7% &#128315;2.8x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>239 Mbps ±2.7% &#128315;3.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>223 Mbps ±3% &#128315;3.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>33.83 Mbps ±4% &#128315;2.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.03 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.65 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>256 Mbps</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>433 Mbps ±2.2% &#128315;7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>404 Mbps ±2.5% &#128315;6.56x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>62.19 Mbps ±2.6% &#128315;4.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>780 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>721 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>94.26 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>236 Mbps ±1.9% &#128315;3.31x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>220 Mbps ±2.6% &#128315;3.28x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>33.31 Mbps ±2.3% &#128315;2.83x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.17 Gbps ±0.2% &#128315;1.74x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.15 Gbps ±0.3% &#128315;1.71x</small></td>
    <td><code>██████████████░░</code> <br> <small>178 Mbps ±2.4% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.13 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.69 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194 Mbps</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>105 Mbps ±1.9% &#128315;48.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>104 Mbps ±1.7% &#128315;44.89x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.84 Mbps ±1.6% &#128315;24.74x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.52 Gbps ±0.3% &#128315;3.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.48 Gbps ±0.9% &#128315;3.18x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>111 Mbps ±1.9% &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.91 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.85 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.7 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.94 Gbps</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>486 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.4 Gbps ±2.4% &#128315;4.78x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.37 Gbps ±2% &#128315;4.35x</small></td>
    <td><code>█████████████░░░</code> <br> <small>401 Mbps ±2.2% &#128315;1.21x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>588 Mbps ±0.4% &#128315;11.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>573 Mbps ±0.2% &#128315;10.37x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>135 Mbps ±2% &#128315;3.6x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.68 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.82 Gbps</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.36 Gbps</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.83 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.81 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>54.65 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.14 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.29 Gbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>26.33 Gbps ±0.2% &#128315;2.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>22.69 Gbps ±1.8% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>5.48 Gbps ±1.7% &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>54.61 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.65 Gbps</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.27 Gbps</b> ±3.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>61.84 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.6 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.29 Gbps</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.03 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>950 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>190 Mbps ±2.2% &#128315;5.45x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±2.4% &#128315;5.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>28.05 Mbps ±2.2% &#128315;4.26x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>439 Mbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>370 Mbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.5 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>441 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>371 Mbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.31 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>936 Mbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>125 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>68.46 Mbps ±4.3% &#128315;14.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>65.29 Mbps ±0.6% &#128315;14.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>9.3 Mbps ±1% &#128315;13.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>91.84 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>89.08 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.69 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>569 Kbps ±9.5% &#128315;161.37x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>59.17 Mbps ±3.2% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>19.43 Mbps ±0.9% &#128315;1.48x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.05 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.52 Gbps</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>330 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>845 Mbps ±2.6% &#128315;4.8x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>784 Mbps ±2.8% &#128315;4.48x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>119 Mbps ±3% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>15.15 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.95 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.18 Gbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>40.53 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>33.74 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>7.26 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████████░</code> <br> <small>37.02 Gbps ±0.5% &#128315;1.09x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>23.24 Gbps ±0.7% &#128315;1.45x</small></td>
    <td><code>█████████████░░░</code> <br> <small>5.71 Gbps ±0.6% &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.85 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>23.28 Gbps</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.81 Gbps</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>16.67 Gbps ±0.4% &#128315;1.43x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>16.52 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>███████████████░</code> <br> <small>8.02 Gbps ±3.6% &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>24.63 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.41 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.34 Gbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>24.15 Gbps ±0.2% &#128315;1.02x</small></td>
    <td><code>████████████████</code> <br> <small>24.02 Gbps ±0.2% &#128315;1.02x</small></td>
    <td><code>██████████████░░</code> <br> <small>9.26 Gbps ±0.3% &#128315;1.12x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>50.62 Mbps</b> ±2.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>168 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>243 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>9.27 Mbps ±0.5% &#128315;5.46x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20.21 Mbps ±0.2% &#128315;8.29x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.14 Mbps ±0.3% &#128315;10.08x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>558.18K ops/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>289.51K ops/s ±2.1% &#128315;1.93x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>559.95K ops/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>287.43K ops/s ±2% &#128315;1.95x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>17.88M ops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>8.9M ops/s ±0.9% &#128315;2.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.32M ops/s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████████████</code> <br> <small>3.22M ops/s ±0.3% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.52M ops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>415.37K ops/s ±0.4% &#128315;3.67x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>18.92M ops/s</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.61M ops/s ±0.7% &#128315;5.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.83M ops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.95M ops/s ±0.7% &#128315;1.97x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.09 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.4 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>69.52 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.27 s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.22 ms ±0.4% &#128315;2.04x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>22.65 ms ±0.3% &#128315;1.83x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>115.03 ms ±0.4% &#128315;1.65x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.46 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.45 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>182.58 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>1.99 ms ±0.4% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.44 ms ±0.2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>245.88 ms ±0.2% &#128315;1.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>466.9 us</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.85 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>97.51 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.17 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.09 ms ±0.3% &#128315;4.48x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>62.38 ms ±0.2% &#128315;10.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.04 s ±0.4% &#128315;10.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>657.43 us ±0.8% &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.55 ms ±0.4% &#128315;3.34x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>327.01 ms ±0.2% &#128315;3.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.42 ms</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.84 ms</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>200.54 ms</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.41 s</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.3 ms</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.77 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>199.84 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.36 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.34 ms</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.79 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>198.86 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.35 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>10.28 ms ±0.4% &#128315;4.4x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>42.96 ms ±0.2% &#128315;2.72x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>525.82 ms ±3% &#128315;2.64x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.42 ms ±0.5% &#128315;1.89x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>31.33 ms ±0.5% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>394.02 ms ±0.6% &#128315;1.98x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
