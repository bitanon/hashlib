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
    <td><code>████████████████</code> <br> <small><b>6.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>484 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.91 Gbps &#128315;1.75x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>3.56 Gbps &#128315;1.67x</small></td>
    <td><code>█████████████░░░</code> <br> <small>380 Mbps &#128315;1.28x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>413 Mbps &#128315;16.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>535 Mbps &#128315;11.12x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>67.38 Mbps &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>744 Mbps &#128315;9.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>697 Mbps &#128315;8.54x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;4.41x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.59 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>137 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████░░░░░░░</code> <br> <small>3.91 Gbps &#128315;1.74x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>2.85 Gbps &#128315;1.61x</small></td>
    <td><code>████████████░░░░</code> <br> <small>101 Mbps &#128315;1.36x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>412 Mbps &#128315;16.53x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>433 Mbps &#128315;10.6x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>16.44 Mbps &#128315;8.35x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.8 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>195 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±0.3% &#128315;1.37x</small></td>
    <td><code>██████████████░░</code> <br> <small>166 Mbps ±1.3% &#128315;1.17x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>444 Mbps ±0.4% &#128315;4.52x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>409 Mbps ±0.6% &#128315;4.4x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>47.53 Mbps ±1.9% &#128315;4.1x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>284 Mbps ±1.2% &#128315;7.06x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>326 Mbps ±2% &#128315;5.53x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>42.24 Mbps ±1.9% &#128315;4.61x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.8% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.31 Gbps ±0.5% &#128315;1.37x</small></td>
    <td><code>██████████████░░</code> <br> <small>165 Mbps ±1.2% &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.27 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>34.68 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.43 Gbps ±0.7% &#128315;1.41x</small></td>
    <td><code>████████████░░░░</code> <br> <small>914 Mbps ±3% &#128315;1.38x</small></td>
    <td><code>████████████░░░░</code> <br> <small>26.16 Mbps ±0.3% &#128315;1.33x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.42 Gbps ±0.9% &#128315;1.41x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>802 Mbps ±1.9% &#128315;1.58x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>18.32 Mbps ±0.6% &#128315;1.89x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.6 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>160 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.08x</small></td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps ±1.1% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>150 Mbps ±1.2% &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.4% &#128315;9.39x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>175 Mbps ±3.7% &#128315;8.33x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.11 Mbps ±1.4% &#128315;6.38x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>199 Mbps ±2.4% &#128315;8.03x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±2.2% &#128315;7.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.53 Mbps ±2.5% &#128315;6.04x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>805 Mbps ±0.2% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>761 Mbps ±0.1% &#128315;1.92x</small></td>
    <td><code>█████████████░░░</code> <br> <small>127 Mbps ±0.3% &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.59 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.46 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>159 Mbps</b> ±0.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.33 Gbps ±1.3% &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>152 Mbps ±1.2% &#128315;1.05x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>170 Mbps ±0.9% &#128315;9.37x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>174 Mbps ±4.4% &#128315;8.4x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>25.03 Mbps ±3.5% &#128315;6.35x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>203 Mbps ±1.9% &#128315;7.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>189 Mbps ±2.2% &#128315;7.74x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>26.51 Mbps ±4.8% &#128315;6x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>806 Mbps ±0.1% &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>759 Mbps ±0.3% &#128315;1.92x</small></td>
    <td><code>█████████████░░░</code> <br> <small>127 Mbps ±0.4% &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.59 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.02 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>27.55 Mbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.48 Gbps ±0.2% &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>928 Mbps ±2.7% &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>25.31 Mbps ±0.6% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>771 Mbps ±1.1% &#128315;2.07x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>531 Mbps ±0.4% &#128315;1.92x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>15.1 Mbps ±3.6% &#128315;1.82x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.55 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.9% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>105 Mbps ±1.2% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±0.5% &#128315;18.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>158 Mbps ±3.3% &#128315;12.99x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.66 Mbps ±0.6% &#128315;9.31x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.83 Mbps ±1.1% &#128315;56.98x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.53 Mbps ±1.3% &#128315;51.77x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.38 Mbps ±1.4% &#128315;34.87x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.5% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>104 Mbps ±1.5% &#128315;1.13x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±3.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.2% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.4% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.1% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>139 Mbps ±0.4% &#128315;18.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>159 Mbps ±3.6% &#128315;12.89x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.72 Mbps ±0.3% &#128315;9.2x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.84 Mbps ±1% &#128315;57.03x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>39.5 Mbps ±1.1% &#128315;51.71x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.38 Mbps ±1.3% &#128315;34.68x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.3% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.69 Gbps ±2.5% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>103 Mbps ±1.4% &#128315;1.14x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.55 Gbps</b> ±0.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.51 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.8% &#128315;1.23x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.21 Gbps ±1.4% &#128315;1.17x</small></td>
    <td><code>██████████████░░</code> <br> <small>29.24 Mbps ±1% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>2.07 Gbps ±0.5% &#128315;1.23x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>941 Mbps ±0.8% &#128315;1.49x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>17.29 Mbps ±1% &#128315;1.88x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.06 Gbps</b> ±3.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.1% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.7% &#128315;1.21x</small></td>
    <td><code>██████████████░░</code> <br> <small>107 Mbps ±1.6% &#128315;1.11x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.96 Mbps ±1.2% &#128315;56.95x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.83 Mbps ±1.5% &#128315;57.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.73 Mbps ±1.2% &#128315;68.86x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.56 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±3.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>2.08 Gbps ±0.4% &#128315;1.23x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.7 Gbps ±2.3% &#128315;1.2x</small></td>
    <td><code>██████████████░░</code> <br> <small>106 Mbps ±1.2% &#128315;1.12x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>44.83 Mbps ±1.1% &#128315;57.05x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>35.77 Mbps ±1.2% &#128315;57.15x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.73 Mbps ±1.4% &#128315;68.83x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.4 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.88 Mbps ±0.8% &#128315;89.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24 Mbps ±1.2% &#128315;86.85x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±1.3% &#128315;76.29x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.2% &#128315;11.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.1% &#128315;11.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.56 Mbps ±3.3% &#128315;7.24x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.37 Mbps ±0.6% &#128315;89.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.88 Mbps ±0.8% &#128315;87.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.84 Mbps ±0.4% &#128315;77.17x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.1% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.1% &#128315;11.2x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.75 Mbps ±2.4% &#128315;7.21x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.34 Mbps ±0.4% &#128315;90.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.04 Mbps ±0.5% &#128315;88.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±0.8% &#128315;76.03x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.1% &#128315;10.67x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.2% &#128315;10.47x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.87 Mbps ±2.5% &#128315;7.1x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1.6% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.4 Mbps ±0.7% &#128315;91.3x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.76 Mbps ±0.9% &#128315;89.62x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.8% &#128315;76.7x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>127 Mbps ±0.1% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.2% &#128315;9.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.97 Mbps ±2.2% &#128315;7.12x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.76 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> ±0.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>134 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>31.17 Mbps ±0.5% &#128315;88.56x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>27.09 Mbps ±0.3% &#128315;85.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.86 Mbps ±1% &#128315;72.33x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>219 Mbps ±0.4% &#128315;12.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.1% &#128315;11.54x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.55 Mbps ±3% &#128315;6.87x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.04 Gbps</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>125 Mbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.41 Mbps ±0.8% &#128315;88.97x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.7% &#128315;85.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.9% &#128315;67.67x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.1% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.2% &#128315;10.97x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>19.62 Mbps ±2.1% &#128315;6.39x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.4 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>26.94 Mbps ±0.9% &#128315;88.92x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.8% &#128315;87.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±1% &#128315;76.34x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>201 Mbps ±0.2% &#128315;11.91x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>185 Mbps ±0.3% &#128315;11.24x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.68 Mbps ±2.9% &#128315;7.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.26 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.08 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.26 Mbps ±0.5% &#128315;89.48x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>23.89 Mbps ±0.6% &#128315;87.17x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.84 Mbps ±0.5% &#128315;77.11x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>194 Mbps ±0.2% &#128315;11.63x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>186 Mbps ±0.2% &#128315;11.21x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.68 Mbps ±3% &#128315;7.2x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.75 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.69 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>142 Mbps</b> ±0.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.32 Mbps ±0.6% &#128315;90.51x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>19.2 Mbps ±0.9% &#128315;88.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.83 Mbps ±1% &#128315;77.38x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>164 Mbps ±0.2% &#128315;10.66x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>161 Mbps ±0.2% &#128315;10.49x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.81 Mbps ±2.7% &#128315;7.16x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.22 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.14 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>141 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>13.42 Mbps ±0.6% &#128315;91.11x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.76 Mbps ±0.7% &#128315;89.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.85 Mbps ±0.7% &#128315;76.28x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>127 Mbps ±0.2% &#128315;9.65x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>121 Mbps ±0.2% &#128315;9.42x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.95 Mbps ±2.2% &#128315;7.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.62 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.37 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>244 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>436 Mbps ±0.4% &#128315;6.01x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>408 Mbps ±0.4% &#128315;5.82x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>64.66 Mbps ±1.3% &#128315;3.78x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>788 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>733 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>99.3 Mbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>231 Mbps ±0.6% &#128315;3.41x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>252 Mbps ±2% &#128315;2.91x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>35.7 Mbps ±0.6% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>232 Mbps ±1.9% &#128315;3.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>217 Mbps ±2.2% &#128315;3.37x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>34.03 Mbps ±2.3% &#128315;2.92x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.04 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.69 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>252 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>434 Mbps ±0.8% &#128315;7.01x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>408 Mbps ±1.2% &#128315;6.59x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>63.47 Mbps ±1.5% &#128315;3.96x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>788 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>732 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.66 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>231 Mbps ±2.9% &#128315;3.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>216 Mbps ±2% &#128315;3.4x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>33.36 Mbps ±3.5% &#128315;2.87x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.05 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.01 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±0.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.18 Gbps ±0.3% &#128315;1.74x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.15 Gbps ±0.2% &#128315;1.74x</small></td>
    <td><code>█████████████░░░</code> <br> <small>175 Mbps ±0.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>5.22 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.82 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>208 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>107 Mbps ±1.7% &#128315;48.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>105 Mbps ±1.3% &#128315;45.7x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.88 Mbps ±0.4% &#128315;26.34x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.53 Gbps ±0.3% &#128315;3.42x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.48 Gbps ±0.3% &#128315;3.25x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>108 Mbps ±0.6% &#128315;1.91x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.97 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>171 Mbps</b> ±3.1% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.79 Gbps</b> ±0.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.18 Gbps</b> ±2.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>652 Mbps</b> ±3.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.4 Gbps ±1.8% &#128315;4.86x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>1.36 Gbps ±1.5% &#128315;4.54x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>369 Mbps ±2.2% &#128315;1.77x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>597 Mbps ±0.1% &#128315;11.37x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>579 Mbps ±0.1% &#128315;10.67x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>129 Mbps ±0.8% &#128315;5.06x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.68 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>9.11 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.41 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>18.78 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.92 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.37 Gbps</b> ±1.2% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>55.17 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30 Gbps</b> ±2.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.48 Gbps</b> ±1.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>26.25 Gbps ±0.2% &#128315;2.1x</small></td>
    <td><code>████████████░░░░</code> <br> <small>23.27 Gbps ±0.9% &#128315;1.29x</small></td>
    <td><code>████████████████</code> <br> <small>5.46 Gbps ±3.8% &#128315;1x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>55.03 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>28.02 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.17 Gbps</b> ±2.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>62.26 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>36.31 Gbps</b> ±1.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> ±6.5% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.04 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>957 Mbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>121 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>188 Mbps ±2.4% &#128315;5.5x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>177 Mbps ±2.3% &#128315;5.42x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>28.07 Mbps ±1.8% &#128315;4.32x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>269 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>225 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.66 Mbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>269 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>225 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.52 Mbps</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>468 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>437 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>62.71 Mbps</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>69.64 Mbps ±1.4% &#128315;6.72x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>64.08 Mbps ±1.8% &#128315;6.82x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>9.08 Mbps ±1.9% &#128315;6.91x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>92.71 Mbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>89.96 Mbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>29 Mbps</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>522 Kbps ±6.5% &#128315;177.64x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>55.72 Mbps ±2.8% &#128315;1.61x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>19.73 Mbps ±0.1% &#128315;1.47x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.14 Gbps</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.61 Gbps</b> ±1.9% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>333 Mbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>851 Mbps ±1.2% &#128315;4.86x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>791 Mbps ±1.2% &#128315;4.56x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>120 Mbps ±0.7% &#128315;2.78x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>11.25 Gbps</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.14 Gbps</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.9 Gbps</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>39.27 Gbps</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>32.28 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.81 Gbps</b> ±1.1% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>38.23 Gbps ±1.5% &#128315;1.03x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>23.01 Gbps ±0.3% &#128315;1.4x</small></td>
    <td><code>█████████████░░░</code> <br> <small>5.73 Gbps ±0.8% &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.38 Gbps</b> ±1.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.84 Gbps</b> ±3.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.81 Gbps</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████████░░░░░</code> <br> <small>16.28 Gbps ±1.6% &#128315;1.44x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>16.22 Gbps ±1.6% &#128315;1.41x</small></td>
    <td><code>███████████████░</code> <br> <small>8.08 Gbps ±0.8% &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>23.98 Gbps</b> ±6.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>24.26 Gbps</b> ±0.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>10.04 Gbps</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>████████████████</code> <br> <small>23.66 Gbps ±5.9% &#128315;1.01x</small></td>
    <td><code>████████████████</code> <br> <small>23.85 Gbps ±0.4% &#128315;1.02x</small></td>
    <td><code>██████████████░░</code> <br> <small>8.99 Gbps ±1.4% &#128315;1.12x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>54.09 Mbps</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>173 Mbps</b> ±2.8% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>248 Mbps</b> ±1.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>9.11 Mbps ±2.1% &#128315;5.93x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>19.81 Mbps ±2.2% &#128315;8.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>23.71 Mbps ±2.3% &#128315;10.48x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>603.42K ops/s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>289.87K ops/s ±0.5% &#128315;2.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>594.17K ops/s</b> ±0.5% &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>████████░░░░░░░░</code> <br> <small>285.83K ops/s ±0.8% &#128315;2.08x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.13M ops/s</b> ±6.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████████░░░░░░░░</code> <br> <small>3.86M ops/s ±2.2% &#128315;2.11x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.13M ops/s</b> ±2.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██████████░░░░░░</code> <br> <small>1.89M ops/s ±1.2% &#128315;1.66x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.15M ops/s</b> ±1.9% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>142.88K ops/s ±1.4% &#128315;8.03x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.15M ops/s</b> ±6.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>2.38M ops/s ±2% &#128315;3.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.06M ops/s</b> ±1.7% &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.31M ops/s ±0.8% &#128315;2.34x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.04 ms</b> ±1.5% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.81 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>65.54 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.15 s</b> ±0.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.24 ms ±0.3% &#128315;2.15x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>22.94 ms ±0.3% &#128315;1.94x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>116.74 ms ±0.2% &#128315;1.78x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.45 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>11.37 ms</b> ±0.1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>181.54 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.45 s</b> ±0.2% &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>1.96 ms ±0.2% &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>15.15 ms ±0.1% &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>241.67 ms ±0.1% &#128315;1.33x</small></td>
    <td></td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>460.05 us</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.7 ms</b> ±0.2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>95.07 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.15 s</b> ±0.8% &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.09 ms ±0.4% &#128315;4.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>62.34 ms ±0.2% &#128315;10.94x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.04 s ±0.3% &#128315;10.91x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>650.12 us ±0.5% &#128315;1.41x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>19.37 ms ±0.5% &#128315;3.4x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>322 ms ±0.7% &#128315;3.39x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.31 ms</b> ±4.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.48 ms</b> ±1% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>194.61 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.21 s</b> ±1.3% &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.19 ms</b> ±2% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.06 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192.6 ms</b> ±0.3% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.24 s</b> ±6% &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.22 ms</b> ±2.6% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>15.11 ms</b> ±0.4% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>192.79 ms</b> ±0.7% &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.21 s</b> ±3.4% &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.18 ms ±0.2% &#128315;4.58x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>42.47 ms ±0.3% &#128315;2.81x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>516.76 ms ±0.3% &#128315;2.68x</small></td>
    <td></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.36 ms ±1.2% &#128315;1.96x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>30.82 ms ±0.4% &#128315;2.04x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>389.3 ms ±0.7% &#128315;2.02x</small></td>
    <td></td>
  </tr>
</tbody>
</table>

> Measured on AMD Ryzen 7 5800X 8-Core Processor, 16 logical processors; windows "Windows 10 Pro for Workstations" 10.0 (Build 19045); Dart 3.14.3 (stable) (Tue Dec 8 00:01:08 2026 -0800) on "windows_x64", AOT
