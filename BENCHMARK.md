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
    <td><code>████████████████</code> <br> <small><b>832 MB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>701 MB/s</b> ±4.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>57.6 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>480 MB/s ±1.2% &#128315;1.73x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>426 MB/s ±4% &#128315;1.64x</small></td>
    <td><code>████████████░░░░</code> <br> <small>44.9 MB/s ±3.9% &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51.9 MB/s ±2.1% &#128315;16.01x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>67 MB/s ±4.7% &#128315;10.47x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.12 MB/s ±3.4% &#128315;7.09x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>91.9 MB/s ±3.3% &#128315;9.04x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>85.6 MB/s ±4.9% &#128315;8.19x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>12.8 MB/s ±3.8% &#128315;4.49x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>837 MB/s</b> ±2.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>526 MB/s</b> ±3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.5 MB/s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>481 MB/s ±1.9% &#128315;1.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>342 MB/s ±2.8% &#128315;1.54x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12 MB/s ±2.6% &#128315;1.2x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>51 MB/s ±7.7% &#128315;16.4x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>54 MB/s ±2.5% &#128315;9.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.02 MB/s ±2.6% &#128315;7.18x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>290 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>261 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.3 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████░░░░░░</code> <br> <small>180 MB/s ±2% &#128315;1.61x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>166 MB/s ±1.5% &#128315;1.57x</small></td>
    <td><code>████████████░░░░</code> <br> <small>20.9 MB/s ±2.9% &#128315;1.35x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>56.9 MB/s ±2.9% &#128315;5.1x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>51.8 MB/s ±2.8% &#128315;5.04x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>5.73 MB/s ±2.8% &#128315;4.93x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>34.6 MB/s ±2.6% &#128315;8.38x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>39.5 MB/s ±2.1% &#128315;6.61x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>5.18 MB/s ±2.6% &#128315;5.46x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>██████████░░░░░░</code> <br> <small>180 MB/s ±2.1% &#128315;1.61x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>166 MB/s ±1.2% &#128315;1.57x</small></td>
    <td><code>████████████░░░░</code> <br> <small>20.8 MB/s ±3.5% &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>292 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>174 MB/s</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████░░░░░░</code> <br> <small>182 MB/s ±0.5% &#128315;1.61x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>115 MB/s ±3.4% &#128315;1.51x</small></td>
    <td><code>████████████░░░░</code> <br> <small>3.36 MB/s ±3% &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>██████████░░░░░░</code> <br> <small>182 MB/s ±0.6% &#128315;1.61x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>102 MB/s ±2.3% &#128315;1.7x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>2.38 MB/s ±2.7% &#128315;1.92x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>215 MB/s</b> ±3.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>197 MB/s</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.8 MB/s</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>182 MB/s ±1.1% &#128315;1.18x</small></td>
    <td><code>█████████████░░░</code> <br> <small>164 MB/s ±1.8% &#128315;1.2x</small></td>
    <td><code>█████████████░░░</code> <br> <small>18.4 MB/s ±2.7% &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.1 MB/s ±1.6% &#128315;10.2x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.7 MB/s ±3.3% &#128315;9.06x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.13 MB/s ±2.3% &#128315;7.3x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.3 MB/s ±2.8% &#128315;8.51x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.5 MB/s ±2.6% &#128315;8.37x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.31 MB/s ±2.6% &#128315;6.89x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>99.4 MB/s ±1.4% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>94 MB/s ±0.9% &#128315;2.09x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>15.5 MB/s ±3.1% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>217 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>197 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.8 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>182 MB/s ±0.4% &#128315;1.19x</small></td>
    <td><code>█████████████░░░</code> <br> <small>164 MB/s ±1.6% &#128315;1.2x</small></td>
    <td><code>█████████████░░░</code> <br> <small>18.2 MB/s ±2.9% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.2 MB/s ±0.7% &#128315;10.26x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>21.7 MB/s ±3.2% &#128315;9.09x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.16 MB/s ±2.7% &#128315;7.21x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>25.7 MB/s ±2.9% &#128315;8.45x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.8 MB/s ±4% &#128315;8.27x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>3.34 MB/s ±3.2% &#128315;6.83x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>100 MB/s ±0.6% &#128315;2.17x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>93.3 MB/s ±4.7% &#128315;2.11x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>15.5 MB/s ±2.4% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>217 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>134 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.59 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>182 MB/s ±0.5% &#128315;1.19x</small></td>
    <td><code>██████████████░░</code> <br> <small>115 MB/s ±2.6% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>3.16 MB/s ±2.2% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>98 MB/s ±0.7% &#128315;2.22x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>66.2 MB/s ±0.5% &#128315;2.02x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.88 MB/s ±2.9% &#128315;1.91x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>345 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>276 MB/s</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.8 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>259 MB/s ±0.6% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.8% &#128315;1.31x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.7 MB/s ±2.7% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.7 MB/s ±0.4% &#128315;19.53x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.8 MB/s ±3.4% &#128315;13.96x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±3.9% &#128315;9.99x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.59 MB/s ±3.2% &#128315;61.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.91 MB/s ±2.8% &#128315;56.31x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>417 kB/s ±2.9% &#128315;37.97x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.5% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.7% &#128315;1.31x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.7 MB/s ±3.2% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>344 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>275 MB/s</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.6 MB/s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.9% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.6% &#128315;1.3x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.4 MB/s ±3.2% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>17.7 MB/s ±0.7% &#128315;19.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.8 MB/s ±3.5% &#128315;13.84x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.59 MB/s ±4.5% &#128315;9.83x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.58 MB/s ±3.1% &#128315;61.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.9 MB/s ±3.1% &#128315;56.01x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>418 kB/s ±3.2% &#128315;37.39x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.8% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>211 MB/s ±2.5% &#128315;1.3x</small></td>
    <td><code>█████████████░░░</code> <br> <small>12.4 MB/s ±3.5% &#128315;1.26x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>344 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>189 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.28 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.7% &#128315;1.33x</small></td>
    <td><code>█████████████░░░</code> <br> <small>150 MB/s ±2.6% &#128315;1.26x</small></td>
    <td><code>██████████████░░</code> <br> <small>3.65 MB/s ±2.9% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.6% &#128315;1.33x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>98 MB/s ±4.7% &#128315;1.93x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>1.58 MB/s ±7.6% &#128315;2.7x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>340 MB/s</b> ±4.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>276 MB/s</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±1.6% &#128315;1.32x</small></td>
    <td><code>████████████░░░░</code> <br> <small>212 MB/s ±3% &#128315;1.3x</small></td>
    <td><code>█████████████░░░</code> <br> <small>13 MB/s ±3.2% &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.59 MB/s ±3.4% &#128315;60.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.44 MB/s ±3% &#128315;62.19x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>214 kB/s ±3.1% &#128315;74.82x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>345 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>278 MB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.9 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>████████████░░░░</code> <br> <small>258 MB/s ±0.6% &#128315;1.34x</small></td>
    <td><code>████████████░░░░</code> <br> <small>213 MB/s ±2.3% &#128315;1.31x</small></td>
    <td><code>█████████████░░░</code> <br> <small>13.1 MB/s ±3.1% &#128315;1.22x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>5.58 MB/s ±3.1% &#128315;61.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>4.43 MB/s ±3.4% &#128315;62.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>213 kB/s ±3% &#128315;74.76x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>294 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>258 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.42 MB/s ±2.4% &#128315;85.96x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.04 MB/s ±2.8% &#128315;84.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2.1% &#128315;76.13x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.9 MB/s ±2.3% &#128315;11.79x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.9 MB/s ±8.7% &#128315;11.27x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.52 MB/s ±3.9% &#128315;7.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>279 MB/s</b> ±1.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>256 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.22 MB/s ±2.1% &#128315;86.44x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.03 MB/s ±2.2% &#128315;84.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>234 kB/s ±2.1% &#128315;76.71x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24 MB/s ±2.6% &#128315;11.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23 MB/s ±2.8% &#128315;11.13x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.8% &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>215 MB/s</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 MB/s</b> ±2.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.46 MB/s ±2% &#128315;87.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.43 MB/s ±2.3% &#128315;85.8x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2.6% &#128315;76.42x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20.4 MB/s ±2.6% &#128315;10.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20 MB/s ±2.4% &#128315;10.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.57 MB/s ±2.4% &#128315;6.98x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>152 MB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 MB/s ±2.7% &#128315;89.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.62 MB/s ±3.2% &#128315;87.96x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2.1% &#128315;76.31x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.9 MB/s ±1.3% &#128315;9.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.3 MB/s ±0.9% &#128315;9.31x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.3% &#128315;6.93x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>343 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>288 MB/s</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.6 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.98 MB/s ±2.1% &#128315;86.14x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.48 MB/s ±1.9% &#128315;82.65x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2% &#128315;70.49x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.4 MB/s ±1.2% &#128315;12.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.2 MB/s ±1.1% &#128315;11.43x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.53 MB/s ±2.8% &#128315;6.54x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>253 MB/s</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.6 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.23 MB/s ±2.1% &#128315;86.88x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.04 MB/s ±2% &#128315;83.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2% &#128315;66.22x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.3 MB/s ±0.9% &#128315;11.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.2 MB/s ±2.4% &#128315;10.9x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.54 MB/s ±2.3% &#128315;6.13x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>297 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>259 MB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.8 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.42 MB/s ±1.8% &#128315;86.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.04 MB/s ±2.2% &#128315;85.32x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±1.9% &#128315;75.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.1 MB/s ±1.2% &#128315;11.81x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.2 MB/s ±0.8% &#128315;11.14x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.8% &#128315;6.98x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>281 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>260 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18 MB/s</b> ±2.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.23 MB/s ±2.1% &#128315;87.1x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.04 MB/s ±2.1% &#128315;85.45x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2.2% &#128315;76.57x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.3 MB/s ±0.8% &#128315;11.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.2 MB/s ±1% &#128315;11.2x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.55 MB/s ±2.7% &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>218 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>211 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.9 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.47 MB/s ±1.8% &#128315;88.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.44 MB/s ±2% &#128315;86.5x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±2.1% &#128315;75.98x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20.6 MB/s ±0.7% &#128315;10.58x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>20.3 MB/s ±0.8% &#128315;10.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.56 MB/s ±2.3% &#128315;6.97x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>153 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>143 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.8 MB/s</b> ±2.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.71 MB/s ±2% &#128315;89.4x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.63 MB/s ±2% &#128315;87.87x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>235 kB/s ±1.8% &#128315;75.97x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16 MB/s ±0.7% &#128315;9.56x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>15.3 MB/s ±0.9% &#128315;9.34x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>2.58 MB/s ±2.3% &#128315;6.9x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>328 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>297 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.8 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>54.1 MB/s ±2.3% &#128315;6.07x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>50.4 MB/s ±2.3% &#128315;5.88x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.88 MB/s ±2.1% &#128315;3.91x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>97.2 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.5 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.3 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>29.1 MB/s ±0.2% &#128315;3.34x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>31.8 MB/s ±2% &#128315;2.85x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.5 MB/s ±2.4% &#128315;2.72x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>31.2 MB/s ±1.9% &#128315;3.12x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>29.1 MB/s ±2.1% &#128315;3.11x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.41 MB/s ±3.3% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>378 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>335 MB/s</b> ±1.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.8 MB/s</b> ±2.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>53.8 MB/s ±2.1% &#128315;7.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>50.1 MB/s ±2.2% &#128315;6.69x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>7.71 MB/s ±2.6% &#128315;4.13x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>97.6 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.4 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.9 MB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>30.3 MB/s ±2.1% &#128315;3.22x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>28.4 MB/s ±2.1% &#128315;3.19x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>4.31 MB/s ±2.5% &#128315;2.77x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>299 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>287 MB/s</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.1 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>146 MB/s ±0.2% &#128315;2.05x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>143 MB/s ±0.2% &#128315;2x</small></td>
    <td><code>█████████████░░░</code> <br> <small>22.2 MB/s ±2.5% &#128315;1.22x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>638 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>583 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>23.7 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.4 MB/s ±2.2% &#128315;47.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.3 MB/s ±2.3% &#128315;43.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1 MB/s ±2.5% &#128315;23.74x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>184 MB/s ±0.4% &#128315;3.48x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>179 MB/s ±0.2% &#128315;3.26x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>13.9 MB/s ±2.4% &#128315;1.71x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>320 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>304 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.2 MB/s</b> ±4.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>846 MB/s</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>744 MB/s</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59 MB/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>171 MB/s ±2.8% &#128315;4.93x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>167 MB/s ±2.7% &#128315;4.44x</small></td>
    <td><code>█████████████░░░</code> <br> <small>47.1 MB/s ±1.3% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>74.5 MB/s ±0.2% &#128315;11.35x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>72.4 MB/s ±0.3% &#128315;10.27x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>17.3 MB/s ±2.7% &#128315;3.42x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.18 GB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.08 GB/s</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>173 MB/s</b> ±3.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.14 GB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.9 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>166 MB/s</b> ±3.6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>10 GB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.05 GB/s</b> ±4.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>771 MB/s</b> ±3.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>3.29 GB/s ±0.1% &#128315;3.04x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.81 GB/s ±2.1% &#128315;1.44x</small></td>
    <td><code>██████████████░░</code> <br> <small>673 MB/s ±2.8% &#128315;1.15x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>10 GB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.51 GB/s</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>393 MB/s</b> ±10.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.75 GB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.81 GB/s</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>175 MB/s</b> ±4.4% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>129 MB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.2 MB/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>23.6 MB/s ±2% &#128315;5.44x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>22.2 MB/s ±2.1% &#128315;5.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>3.49 MB/s ±2.3% &#128315;4.36x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>75.4 MB/s</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.9 MB/s</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.62 MB/s</b> ±2.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>75.4 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.5 MB/s</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.58 MB/s</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>160 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>148 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>18.6 MB/s</b> ±2.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>8.65 MB/s ±1.3% &#128315;18.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.99 MB/s ±2% &#128315;18.55x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.14 MB/s ±2.4% &#128315;16.38x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>11.4 MB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.9 MB/s</b> ±4.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.54 MB/s</b> ±3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>67.8 kB/s ±8.2% &#128315;168.39x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>7.04 MB/s ±7.3% &#128315;1.55x</small></td>
    <td><code>████████████░░░░</code> <br> <small>2.68 MB/s ±2.7% &#128315;1.32x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>554 MB/s</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>479 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>42.2 MB/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>105 MB/s ±2.6% &#128315;5.28x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>97.3 MB/s ±2.6% &#128315;4.92x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>14.6 MB/s ±1.8% &#128315;2.89x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.25 GB/s</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.23 GB/s</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.24 GB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.68 GB/s</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.6 GB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.03 GB/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>█████████████░░░</code> <br> <small>4.64 GB/s ±0.7% &#128315;1.22x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.85 GB/s ±1.8% &#128315;1.61x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>702 MB/s ±1.2% &#128315;1.46x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.18 GB/s</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.09 GB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.01 GB/s</b> ±3.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>2.1 GB/s ±0.7% &#128315;1.51x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.06 GB/s ±0.7% &#128315;1.5x</small></td>
    <td><code>███████████████░</code> <br> <small>970 MB/s ±1.8% &#128315;1.04x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.41 GB/s</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.33 GB/s</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.53 GB/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>3 GB/s ±0.6% &#128315;1.47x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>2.99 GB/s ±0.6% &#128315;1.45x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.15 GB/s ±0.5% &#128315;1.34x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** crypto 1.33x slower (36 cells) · hash 8.7x slower (24 cells) · PointyCastle 21.73x slower (84 cells) · cryptography 2x slower (33 cells) · sha3 9.31x slower (30 cells) · archive 1.39x slower (9 cells)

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
    <td><code>████████████████</code> <br> <small><b>8.7 MB/s</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.2 MB/s</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>40.5 MB/s</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>1.16 MB/s ±0.4% &#128315;7.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>2.53 MB/s ±0.3% &#128315;11.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.02 MB/s ±0.6% &#128315;13.39x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>634 kops/s</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>291 kops/s ±0.5% &#128315;2.18x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>628 kops/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>288 kops/s ±1.4% &#128315;2.18x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>18.9 Mops/s</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>9.14 Mops/s ±1.1% &#128315;2.06x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.38 Mops/s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████████████░</code> <br> <small>3.16 Mops/s ±0.6% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 Mops/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>406 kops/s ±2.9% &#128315;4x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>19.6 Mops/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>3.72 Mops/s ±1.3% &#128315;5.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.91 Mops/s</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>1.86 Mops/s ±1.7% &#128315;2.1x</small></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** otp 2.18x slower (2 cells) · uuid 2.5x slower (5 cells)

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
    <td><code>████████████████</code> <br> <small><b>939.2 µs</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.74 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>61.43 ms</b> ±2.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.25 ms ±0.4% &#128315;2.4x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>23.23 ms ±1% &#128315;2.16x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>118.49 ms ±0.7% &#128315;1.93x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.47 ms</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.51 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>183.73 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.47 s</b> ±0.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>1.98 ms ±0.6% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.36 ms ±0.3% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>244.59 ms ±0.2% &#128315;1.33x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>469.87 µs</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.57 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>75.99 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>916.77 ms</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.08 ms ±0.4% &#128315;4.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.34 ms ±0.3% &#128315;13.64x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.04 s ±0.4% &#128315;13.65x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>644.22 µs ±0.6% &#128315;1.37x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>19.18 ms ±0.6% &#128315;4.2x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>319.21 ms ±0.5% &#128315;4.2x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.16 ms</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.97 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>177.91 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.24 s</b> ±6.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.03 ms</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.65 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>175.52 ms</b> ±1.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.18 s</b> ±5.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.07 ms</b> ±1.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.71 ms</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>176.85 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.19 s</b> ±1.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.21 ms ±0.5% &#128315;4.93x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>43.03 ms ±0.8% &#128315;3.14x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>526.86 ms ±1.3% &#128315;2.98x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>4.44 ms ±1.9% &#128315;2.14x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>31.58 ms ±1.2% &#128315;2.3x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>397.96 ms ±1.5% &#128315;2.25x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> **Geomean vs baseline:** PointyCastle 4.49x slower (6 cells) · cryptography 2.54x slower (6 cells)

> Measured on 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.4 (stable) (Tue Dec 15 00:00:34 2026 -0800) on "windows_x64", AOT; peak memory 4.07 GiB
