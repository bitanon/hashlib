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
    <th>2 MiB message</th>
    <th>1 KiB message</th>
    <th>10 B message</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="4">MD5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>841 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>706 MB/s</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.2 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>485 MB/s ±1.5% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>428 MB/s ±2.7% &#128315;1.65x</small></td>
    <td><code>████████████░░░░</code> <br> <small>44.7 MB/s ±3.1% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.3 MB/s ±2.8% &#128315;16.07x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>67.6 MB/s ±2.1% &#128315;10.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.11 MB/s ±2.6% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>90.4 MB/s ±3.9% &#128315;9.3x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>84.4 MB/s ±2.6% &#128315;8.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>13.2 MB/s ±2.7% &#128315;4.48x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>846 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>532 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.7 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>489 MB/s ±0.2% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>343 MB/s ±2% &#128315;1.55x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.1 MB/s ±4.9% &#128315;1.22x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>52.7 MB/s ±0.5% &#128315;16.05x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>54.3 MB/s ±2% &#128315;9.79x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.03 MB/s ±3.1% &#128315;7.25x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>250 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.3 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.2% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>170 MB/s ±1.4% &#128315;1.48x</small></td>
    <td><code>█████████████░░░</code> <br> <small>21.1 MB/s ±2% &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>55.4 MB/s ±2.8% &#128315;5.08x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>50.8 MB/s ±2.1% &#128315;4.93x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>5.93 MB/s ±2% &#128315;4.42x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>35.8 MB/s ±0.5% &#128315;7.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>40.5 MB/s ±1.8% &#128315;6.18x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>5.32 MB/s ±2.3% &#128315;4.93x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.3% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>169 MB/s ±1.2% &#128315;1.48x</small></td>
    <td><code>█████████████░░░</code> <br> <small>21.1 MB/s ±2.7% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>168 MB/s</b> ±3.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.44 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.3% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>118 MB/s ±3% &#128315;1.43x</small></td>
    <td><code>████████████░░░░</code> <br> <small>3.41 MB/s ±2.3% &#128315;1.3x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>186 MB/s ±0.2% &#128315;1.51x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>104 MB/s ±1.9% &#128315;1.61x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>2.39 MB/s ±1.7% &#128315;1.86x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>211 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>183 MB/s ±0.4% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>164 MB/s ±1.1% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>18.9 MB/s ±2.7% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.1 MB/s ±1.4% &#128315;9.99x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.5 MB/s ±3.3% &#128315;8.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±2.7% &#128315;6.71x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.6 MB/s ±2.4% &#128315;8.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.2% &#128315;8.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±3.9% &#128315;6.71x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>99.4 MB/s ±0.4% &#128315;2.12x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>93.1 MB/s ±0.3% &#128315;2.06x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.7 MB/s ±2.2% &#128315;1.34x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>210 MB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>193 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21.1 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>182 MB/s ±1.8% &#128315;1.16x</small></td>
    <td><code>██████████████░░</code> <br> <small>165 MB/s ±1.8% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>19 MB/s ±2.6% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.3 MB/s ±1.6% &#128315;9.9x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.9% &#128315;8.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.19 MB/s ±1.9% &#128315;6.62x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±2.5% &#128315;9.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.8 MB/s ±2.5% &#128315;8.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.16 MB/s ±2.4% &#128315;6.67x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>99.6 MB/s ±0.5% &#128315;2.11x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>93.9 MB/s ±0.4% &#128315;2.05x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.8 MB/s ±2.3% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>212 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>129 MB/s</b> ±3.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>183 MB/s ±0.5% &#128315;1.15x</small></td>
    <td><code>██████████████░░</code> <br> <small>114 MB/s ±4.8% &#128315;1.13x</small></td>
    <td><code>███████████████░</code> <br> <small>3.21 MB/s ±2.3% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>95.2 MB/s ±1% &#128315;2.22x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>65.2 MB/s ±0.9% &#128315;1.98x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.86 MB/s ±3.1% &#128315;1.87x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>336 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>270 MB/s</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.3% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.1 MB/s ±1.8% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.6 MB/s ±0.3% &#128315;19.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.7 MB/s ±2.9% &#128315;13.73x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±1.7% &#128315;9.75x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.73 MB/s ±2.5% &#128315;58.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5 MB/s ±3.3% &#128315;53.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>421 kB/s ±3.1% &#128315;36.69x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.7% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>█████████████░░░</code> <br> <small>13 MB/s ±1.9% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>270 MB/s</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.2 MB/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±1.4% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>210 MB/s ±2.2% &#128315;1.28x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.8 MB/s ±1.9% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.5 MB/s ±1.6% &#128315;19.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.7 MB/s ±2.1% &#128315;13.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±2.1% &#128315;9.56x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.2% &#128315;58.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.99 MB/s ±3.1% &#128315;54.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>421 kB/s ±2.9% &#128315;36x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>257 MB/s ±1.7% &#128315;1.29x</small></td>
    <td><code>████████████░░░░</code> <br> <small>210 MB/s ±2.4% &#128315;1.29x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.8 MB/s ±1.3% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>333 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>182 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.02 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±2% &#128315;1.3x</small></td>
    <td><code>█████████████░░░</code> <br> <small>150 MB/s ±2.5% &#128315;1.21x</small></td>
    <td><code>███████████████░</code> <br> <small>3.68 MB/s ±2.1% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±1.9% &#128315;1.3x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>102 MB/s ±4.7% &#128315;1.79x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.69 MB/s ±9.4% &#128315;2.38x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>271 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>255 MB/s ±1.8% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.28x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.2 MB/s ±2.4% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.1% &#128315;57.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.49 MB/s ±3.3% &#128315;60.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>216 kB/s ±3.7% &#128315;71.61x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>271 MB/s</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.5 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>256 MB/s ±2.1% &#128315;1.3x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±4.6% &#128315;1.29x</small></td>
    <td><code>██████████████░░</code> <br> <small>13.2 MB/s ±2.4% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.72 MB/s ±3.2% &#128315;57.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.48 MB/s ±3.4% &#128315;60.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>216 kB/s ±3.2% &#128315;71.57x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>294 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.51 MB/s ±2.8% &#128315;83.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±3% &#128315;81.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.9% &#128315;74.41x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.8% &#128315;12.13x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.5 MB/s ±1.8% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.7% &#128315;7.07x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>279 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.33 MB/s ±2.5% &#128315;83.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±2.6% &#128315;81.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.87x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.4 MB/s ±1.7% &#128315;11.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.8% &#128315;11.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±3% &#128315;7.09x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>216 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>209 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.7% &#128315;84.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.51 MB/s ±2.9% &#128315;83.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 kB/s ±2.9% &#128315;74.57x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.9 MB/s ±1.7% &#128315;10.86x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.6 MB/s ±1.8% &#128315;10.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.56 MB/s ±3.1% &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 MB/s ±3% &#128315;85.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.68 MB/s ±2.9% &#128315;84.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±3% &#128315;74.47x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.5 MB/s ±1.7% &#128315;9.76x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>14.9 MB/s ±1.5% &#128315;9.52x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.3% &#128315;6.99x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>341 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>286 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.8 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.11 MB/s ±2.7% &#128315;83.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.58 MB/s ±2.6% &#128315;80.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.8% &#128315;69.3x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.3 MB/s ±1.8% &#128315;12.99x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.7% &#128315;11.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.9% &#128315;6.6x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>279 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>252 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.8 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.33 MB/s ±3.8% &#128315;83.76x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±3% &#128315;80.33x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±3.1% &#128315;65.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±1.8% &#128315;11.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.5% &#128315;11.24x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.54 MB/s ±2.4% &#128315;6.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>294 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>256 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.52 MB/s ±2.7% &#128315;83.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±2.9% &#128315;81.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.46x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.2 MB/s ±1.9% &#128315;12.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.4 MB/s ±1.6% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.56 MB/s ±3% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>280 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>257 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.34 MB/s ±3% &#128315;83.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.14 MB/s ±3.1% &#128315;81.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.6% &#128315;74.09x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.4 MB/s ±1.8% &#128315;11.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.5 MB/s ±1.6% &#128315;11.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.54 MB/s ±2.4% &#128315;7.04x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>216 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>209 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.1 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.8% &#128315;84.68x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.51 MB/s ±2.8% &#128315;83.27x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>243 kB/s ±2.8% &#128315;74.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.9 MB/s ±1.7% &#128315;10.85x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.6 MB/s ±1.6% &#128315;10.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.57 MB/s ±2.8% &#128315;7.06x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 MB/s ±2.6% &#128315;85.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.68 MB/s ±2.8% &#128315;84.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>242 kB/s ±2.7% &#128315;74.51x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.5 MB/s ±1.7% &#128315;9.77x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>14.9 MB/s ±1.6% &#128315;9.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.5% &#128315;6.98x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>324 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>293 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.7 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>53.5 MB/s ±2.3% &#128315;6.04x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>50.2 MB/s ±2.3% &#128315;5.83x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.95 MB/s ±2.5% &#128315;3.86x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>96.9 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.2 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.4 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.6 MB/s ±1.6% &#128315;3.39x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>31.5 MB/s ±2% &#128315;2.86x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.48 MB/s ±1.6% &#128315;2.77x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>30.1 MB/s ±2.8% &#128315;3.22x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.2 MB/s ±2.3% &#128315;3.2x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.35 MB/s ±3.8% &#128315;2.85x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>373 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>332 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.1 MB/s</b> ±2.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>53.7 MB/s ±2.1% &#128315;6.95x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>50.1 MB/s ±1.7% &#128315;6.63x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.82 MB/s ±1.9% &#128315;4.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>98 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.8 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.2 MB/s</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>30.2 MB/s ±2.6% &#128315;3.25x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.2 MB/s ±2.5% &#128315;3.22x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.33 MB/s ±1.8% &#128315;2.81x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>298 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>286 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.8 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>145 MB/s ±1.8% &#128315;2.06x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>142 MB/s ±2% &#128315;2.01x</small></td>
    <td><code>█████████████░░░</code> <br> <small>22.2 MB/s ±2.4% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>635 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>582 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.1 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.7 MB/s ±2% &#128315;46.35x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.5 MB/s ±1.7% &#128315;43.25x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.01 MB/s ±2.7% &#128315;23.81x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>188 MB/s ±1.6% &#128315;3.38x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>182 MB/s ±1.4% &#128315;3.2x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>13.8 MB/s ±2% &#128315;1.75x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>314 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>301 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.2 MB/s</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>847 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>751 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.9 MB/s</b> ±2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>171 MB/s ±1.8% &#128315;4.97x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>166 MB/s ±2.1% &#128315;4.52x</small></td>
    <td><code>█████████████░░░</code> <br> <small>48 MB/s ±4.2% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>74.1 MB/s ±1.5% &#128315;11.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>71.8 MB/s ±1.4% &#128315;10.45x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>16.7 MB/s ±2.1% &#128315;3.58x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.17 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.09 GB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.18 GB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.95 GB/s</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 MB/s</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.94 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.06 GB/s</b> ±4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>781 MB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>3.27 GB/s ±1.5% &#128315;3.04x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.83 GB/s ±2.3% &#128315;1.44x</small></td>
    <td><code>█████████████░░░</code> <br> <small>651 MB/s ±4.6% &#128315;1.2x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.94 GB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 GB/s</b> ±5.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>400 MB/s</b> ±3.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.65 GB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.07 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>175 MB/s</b> ±4.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>128 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.3 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>23.3 MB/s ±2.2% &#128315;5.48x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>21.9 MB/s ±1.9% &#128315;5.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>3.48 MB/s ±2.2% &#128315;4.39x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>73.7 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.5 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>73.5 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.58 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>159 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>146 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.3 MB/s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.63 MB/s ±1.5% &#128315;18.46x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.02 MB/s ±1.7% &#128315;18.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.14 MB/s ±1.3% &#128315;15.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>11.4 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.1 MB/s</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.57 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.5 kB/s ±4.5% &#128315;182.93x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>7.46 MB/s ±2.5% &#128315;1.49x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.42 MB/s ±2.5% &#128315;1.48x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>543 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>473 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>43.5 MB/s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>102 MB/s ±2.6% &#128315;5.3x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>95.5 MB/s ±2.3% &#128315;4.96x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>15.3 MB/s ±2.8% &#128315;2.85x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.23 GB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.22 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 GB/s</b> ±3.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.62 GB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.58 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.07 GB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>█████████████░░░</code> <br> <small>4.6 GB/s ±2.2% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.86 GB/s ±2.6% &#128315;1.6x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>708 MB/s ±2% &#128315;1.51x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.08 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.03 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.04 GB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>2.06 GB/s ±2.7% &#128315;1.5x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.05 GB/s ±1.7% &#128315;1.47x</small></td>
    <td><code>███████████████░</code> <br> <small>1.01 GB/s ±3.3% &#128315;1.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.38 GB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.32 GB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.58 GB/s</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>2.99 GB/s ±2.3% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.98 GB/s ±1.7% &#128315;1.45x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.17 GB/s ±1.8% &#128315;1.34x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** crypto 1.28x slower (36 cells) · hash 8.49x slower (24 cells) · PointyCastle 21.41x slower (84 cells) · cryptography 1.94x slower (33 cells) · sha3 9.5x slower (30 cells) · archive 1.39x slower (9 cells)

### Key Expansion

<table>
<thead>
  <tr>
    <th>Algorithm</th>
    <th>Library</th>
    <th>32 B key</th>
    <th>256 B key</th>
    <th>7.97 KiB key</th>
  </tr>
</thead>
<tbody>
  <tr>
    <td rowspan="2">HKDF-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.74 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>21.8 MB/s</b> ±1.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.3 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.08 MB/s ±1.5% &#128315;6.27x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.34 MB/s ±1.5% &#128315;9.29x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.79 MB/s ±1.6% &#128315;11.25x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>603 kops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>296 kops/s ±2.6% &#128315;2.04x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>601 kops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>293 kops/s ±2.2% &#128315;2.05x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19.9 Mops/s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>9.4 Mops/s ±0.9% &#128315;2.12x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.4 Mops/s</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████████████</code> <br> <small>3.34 Mops/s ±1.4% &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.5 Mops/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>413 kops/s ±3.5% &#128315;3.64x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19 Mops/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.89 Mops/s ±0.3% &#128315;4.88x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.84 Mops/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.96 Mops/s ±2.3% &#128315;1.96x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** otp 2.05x slower (2 cells) · uuid 2.37x slower (5 cells)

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
    <td><code>████████████████</code> <br> <small><b>960.22 µs</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.97 ms</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.04 ms</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.03 s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.31 ms ±2.3% &#128315;2.41x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>23.82 ms ±1.9% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>118.81 ms ±2.8% &#128315;1.91x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.48 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.6 ms</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>184.64 ms</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.48 s</b> ±2.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.01 ms ±2% &#128315;1.36x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.67 ms ±2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>249.08 ms ±2.1% &#128315;1.35x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>478.07 µs</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.68 ms</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>93.64 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.11 s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.28 ms ±1.8% &#128315;4.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>67.97 ms ±1.7% &#128315;11.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.13 s ±1.4% &#128315;12.1x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>664.97 µs ±2.2% &#128315;1.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.73 ms ±2.2% &#128315;3.48x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>327.32 ms ±3.3% &#128315;3.5x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.11 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.54 ms</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176.21 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.14 s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.28 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>173.63 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.1 s</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.03 ms</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.38 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176.09 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.13 s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.14 ms ±0.3% &#128315;5x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>42.7 ms ±0.4% &#128315;3.19x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>526.2 ms ±1.5% &#128315;2.99x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>4.43 ms ±0.4% &#128315;2.18x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>31.61 ms ±0.6% &#128315;2.36x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>398.24 ms ±1.3% &#128315;2.26x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** PointyCastle 4.37x slower (6 cells) · cryptography 2.41x slower (6 cells)

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT; peak memory 2.56 GiB
