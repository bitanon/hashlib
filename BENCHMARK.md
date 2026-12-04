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
    <td><code>████████████████</code> <br> <small><b>3.82 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.48 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>378 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>3.47 Gbps &#128315;1.1x</small></td>
    <td><code>██████████████░░</code> <br> <small>3.15 Gbps &#128315;1.1x</small></td>
    <td><code>███████████████░</code> <br> <small>345 Mbps &#128315;1.09x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>379 Mbps &#128315;10.08x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>511 Mbps &#128315;6.82x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>64.91 Mbps &#128315;5.82x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>710 Mbps &#128315;5.38x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>659 Mbps &#128315;5.28x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>101 Mbps &#128315;3.74x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(MD5)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.85 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.78 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>96.33 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>██████████████░░</code> <br> <small>3.46 Gbps &#128315;1.11x</small></td>
    <td><code>██████████████░░</code> <br> <small>2.51 Gbps &#128315;1.11x</small></td>
    <td><code>███████████████░</code> <br> <small>90.24 Mbps &#128315;1.07x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>378 Mbps &#128315;10.19x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>406 Mbps &#128315;6.87x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>15.9 Mbps &#128315;6.06x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.66 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>199 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.2 Gbps &#128315;1.39x</small></td>
    <td><code>█████████████░░░</code> <br> <small>158 Mbps &#128315;1.26x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>431 Mbps &#128315;4.21x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>394 Mbps &#128315;4.22x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>46.19 Mbps &#128315;4.31x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>261 Mbps &#128315;6.93x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>305 Mbps &#128315;5.45x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>41.4 Mbps &#128315;4.81x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>1.2 Gbps &#128315;1.38x</small></td>
    <td><code>█████████████░░░</code> <br> <small>157 Mbps &#128315;1.27x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-1)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.81 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.16 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>31.99 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>████████████░░░░</code> <br> <small>859 Mbps &#128315;1.35x</small></td>
    <td><code>████████████░░░░</code> <br> <small>24.85 Mbps &#128315;1.29x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>███████████░░░░░</code> <br> <small>1.3 Gbps &#128315;1.39x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>749 Mbps &#128315;1.55x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>17.24 Mbps &#128315;1.86x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.22 Gbps &#128315;1.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>140 Mbps &#128315;1.18x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>155 Mbps &#128315;9.25x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;7.87x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.27 Mbps &#128315;6.79x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>176 Mbps &#128315;8.16x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>168 Mbps &#128315;7.89x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.51 Mbps &#128315;6.73x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>727 Mbps &#128315;1.98x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>689 Mbps &#128315;1.93x</small></td>
    <td><code>████████████░░░░</code> <br> <small>119 Mbps &#128315;1.38x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>165 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps &#128315;1.07x</small></td>
    <td><code>███████████████░</code> <br> <small>1.23 Gbps &#128315;1.08x</small></td>
    <td><code>██████████████░░</code> <br> <small>142 Mbps &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>156 Mbps &#128315;9.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>168 Mbps &#128315;7.92x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.48 Mbps &#128315;6.72x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>181 Mbps &#128315;7.94x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>169 Mbps &#128315;7.87x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>24.08 Mbps &#128315;6.83x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>731 Mbps &#128315;1.97x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>689 Mbps &#128315;1.93x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>117 Mbps &#128315;1.4x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-256)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.42 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>935 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>26.07 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>███████████████░</code> <br> <small>1.34 Gbps &#128315;1.06x</small></td>
    <td><code>███████████████░</code> <br> <small>861 Mbps &#128315;1.09x</small></td>
    <td><code>███████████████░</code> <br> <small>23.76 Mbps &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>686 Mbps &#128315;2.07x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>486 Mbps &#128315;1.92x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>14.17 Mbps &#128315;1.84x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>120 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.21x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>97.29 Mbps &#128315;1.24x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>127 Mbps &#128315;18.29x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>149 Mbps &#128315;13.09x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.22 Mbps &#128315;9.85x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.36 Mbps &#128315;53.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.27 Mbps &#128315;51.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.21 Mbps &#128315;37.51x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>96.38 Mbps &#128315;1.25x</small></td>
  </tr>
  <tr>
    <td rowspan="5">SHA-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>114 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.9 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>98.32 Mbps &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>127 Mbps &#128315;18.2x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>151 Mbps &#128315;12.93x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>12.22 Mbps &#128315;9.32x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.41 Mbps &#128315;53.42x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>38.19 Mbps &#128315;51.07x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>3.2 Mbps &#128315;35.57x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>98 Mbps &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td rowspan="3">HMAC(SHA-512)</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.34 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>30.83 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>1.14 Gbps &#128315;1.18x</small></td>
    <td><code>██████████████░░</code> <br> <small>27.91 Mbps &#128315;1.1x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.21x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>891 Mbps &#128315;1.51x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>16.47 Mbps &#128315;1.87x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.6 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>99.18 Mbps &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.42 Mbps &#128315;53.43x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>34.43 Mbps &#128315;56.74x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.65 Mbps &#128315;71.72x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA-512/256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.32 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.96 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>119 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>crypto</td>
    <td><code>█████████████░░░</code> <br> <small>1.91 Gbps &#128315;1.22x</small></td>
    <td><code>█████████████░░░</code> <br> <small>1.61 Gbps &#128315;1.22x</small></td>
    <td><code>██████████████░░</code> <br> <small>102 Mbps &#128315;1.16x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>43.29 Mbps &#128315;53.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>34.5 Mbps &#128315;56.78x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.65 Mbps &#128315;72.11x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.19 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.37 Mbps &#128315;86.18x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.89 Mbps &#128315;83.49x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;75.24x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>161 Mbps &#128315;13.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps &#128315;11.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.98 Mbps &#128315;7.03x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.92 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>134 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.43 Mbps &#128315;84.72x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.87 Mbps &#128315;83.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;75.9x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>178 Mbps &#128315;11.64x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps &#128315;11.26x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.97 Mbps &#128315;7.05x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.67 Mbps &#128315;85.83x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.38 Mbps &#128315;84.54x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;75.35x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>148 Mbps &#128315;10.83x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>147 Mbps &#128315;10.55x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.91 Mbps &#128315;7.04x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHA3-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.05 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.89 Mbps &#128315;86.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.22 Mbps &#128315;85.82x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.75 Mbps &#128315;75.61x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>113 Mbps &#128315;9.89x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;9.55x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.75 Mbps &#128315;7.07x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.71 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>126 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>30.14 Mbps &#128315;83.73x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.79 Mbps &#128315;68.93x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;71.66x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>139 Mbps &#128315;18.11x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>184 Mbps &#128315;9.28x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.69 Mbps &#128315;6.75x</small></td>
  </tr>
  <tr>
    <td rowspan="3">SHAKE-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.07 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>117 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>24.34 Mbps &#128315;85.06x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.88 Mbps &#128315;81.61x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;66.48x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>175 Mbps &#128315;11.84x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps &#128315;10.99x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>18.74 Mbps &#128315;6.26x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-224</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.19 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>102 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>25.83 Mbps &#128315;84.75x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.91 Mbps &#128315;83.57x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.7 Mbps &#128315;59.91x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>184 Mbps &#128315;11.9x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>98.68 Mbps &#128315;19.4x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>18.41 Mbps &#128315;5.54x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.02 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.91 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>21.1 Mbps &#128315;95.92x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>22.86 Mbps &#128315;83.67x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.77 Mbps &#128315;75.18x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>178 Mbps &#128315;11.38x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>170 Mbps &#128315;11.23x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.98 Mbps &#128315;7x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-384</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.6 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.55 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.54 Mbps &#128315;86.41x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>18.28 Mbps &#128315;84.66x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;75.71x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>145 Mbps &#128315;11.02x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>147 Mbps &#128315;10.51x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.92 Mbps &#128315;7.04x</small></td>
  </tr>
  <tr>
    <td rowspan="3">Keccak-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.12 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.05 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>133 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.9 Mbps &#128315;86.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>12.24 Mbps &#128315;85.8x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1.76 Mbps &#128315;75.44x</small></td>
  </tr>
  <tr>
    <td>sha3</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>115 Mbps &#128315;9.7x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>110 Mbps &#128315;9.54x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>18.95 Mbps &#128315;7.01x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.12 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>231 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>397 Mbps &#128315;5.86x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>374 Mbps &#128315;5.66x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>60.34 Mbps &#128315;3.82x</small></td>
  </tr>
  <tr>
    <td rowspan="3">RIPEMD-160</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>716 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>666 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>90.85 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>hash</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>212 Mbps &#128315;3.37x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>237 Mbps &#128315;2.81x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>34.36 Mbps &#128315;2.64x</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>211 Mbps &#128315;3.39x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>198 Mbps &#128315;3.36x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>31.78 Mbps &#128315;2.86x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.7 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2.41 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>229 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>403 Mbps &#128315;6.7x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>379 Mbps &#128315;6.36x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>59.66 Mbps &#128315;3.84x</small></td>
  </tr>
  <tr>
    <td rowspan="2">RIPEMD-320</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>718 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>666 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>89.05 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>209 Mbps &#128315;3.44x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>200 Mbps &#128315;3.32x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>30.93 Mbps &#128315;2.88x</small></td>
  </tr>
  <tr>
    <td rowspan="2">BLAKE-2s</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.9 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.87 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>201 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.06 Gbps &#128315;1.8x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.04 Gbps &#128315;1.79x</small></td>
    <td><code>█████████████░░░</code> <br> <small>168 Mbps &#128315;1.19x</small></td>
  </tr>
  <tr>
    <td rowspan="3">BLAKE-2b</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>4.72 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.48 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>191 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>103 Mbps &#128315;45.6x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>102 Mbps &#128315;44.02x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>7.69 Mbps &#128315;24.91x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.4 Gbps &#128315;3.36x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>1.37 Gbps &#128315;3.28x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>103 Mbps &#128315;1.87x</small></td>
  </tr>
  <tr>
    <td>BLAKE3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.78 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>157 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Poly1305</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.03 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.69 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>644 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.29 Gbps &#128315;4.67x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>1.24 Gbps &#128315;4.6x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>345 Mbps &#128315;1.87x</small></td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>542 Mbps &#128315;11.12x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>531 Mbps &#128315;10.72x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>129 Mbps &#128315;4.99x</small></td>
  </tr>
  <tr>
    <td>XXH32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.57 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.01 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.32 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>XXH64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>15.83 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>14.42 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">XXH3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>49.74 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>22.3 Gbps</b> &#127775;</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>603 Mbps </small></td>
  </tr>
  <tr>
    <td>xxh3</td>
    <td><code>████████░░░░░░░░</code> <br> <small>24.32 Gbps &#128315;2.05x</small></td>
    <td><code>███████████████░</code> <br> <small>21.3 Gbps &#128315;1.05x</small></td>
    <td><code>████████████████</code> <br> <small><b>5.24 Gbps</b> &#128314;8.69x</small></td>
  </tr>
  <tr>
    <td>XXH128</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>50.44 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>20.97 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>540 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Rapidhash</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>56.33 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>33.76 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1.3 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">SM3</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>932 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>859 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>118 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>179 Mbps &#128315;5.21x</small></td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>167 Mbps &#128315;5.16x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>26.62 Mbps &#128315;4.44x</small></td>
  </tr>
  <tr>
    <td>Streebog-256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>246 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>207 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.62 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Streebog-512</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>247 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>207 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.59 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">Whirlpool</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>436 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>409 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>59.63 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>65.16 Mbps &#128315;6.68x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>60.71 Mbps &#128315;6.74x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.63 Mbps &#128315;6.91x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD2</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>82.6 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>80.01 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>25.87 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>643 Kbps &#128315;128.43x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>53.18 Mbps &#128315;1.5x</small></td>
    <td><code>███████████░░░░░</code> <br> <small>18.14 Mbps &#128315;1.43x</small></td>
  </tr>
  <tr>
    <td rowspan="2">MD4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.74 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>3.3 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>296 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>783 Mbps &#128315;4.78x</small></td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>726 Mbps &#128315;4.54x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>116 Mbps &#128315;2.56x</small></td>
  </tr>
  <tr>
    <td>CRC16</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>9.09 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.97 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.71 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.52 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>8.41 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>4.5 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.79 Gbps &#128315;2.25x</small></td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.8 Gbps &#128315;2.22x</small></td>
    <td><code>████████████████</code> <br> <small>4.39 Gbps &#128315;1.02x</small></td>
  </tr>
  <tr>
    <td rowspan="2">CRC64</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>6.98 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.56 Gbps</b> &#127775;</small></td>
    <td><code>█████████████░░░</code> <br> <small>3.49 Gbps </small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>██████████░░░░░░</code> <br> <small>4.26 Gbps &#128315;1.64x</small></td>
    <td><code>████████████░░░░</code> <br> <small>4.27 Gbps &#128315;1.3x</small></td>
    <td><code>████████████████</code> <br> <small><b>4.31 Gbps</b> &#128314;1.24x</small></td>
  </tr>
  <tr>
    <td rowspan="2">Adler-32</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>13.95 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>13.65 Gbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>5.02 Gbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>archive</td>
    <td><code>██████████░░░░░░</code> <br> <small>8.52 Gbps &#128315;1.64x</small></td>
    <td><code>██████████░░░░░░</code> <br> <small>8.41 Gbps &#128315;1.62x</small></td>
    <td><code>██████████████░░</code> <br> <small>4.53 Gbps &#128315;1.11x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>52.47 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>164 Mbps</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>233 Mbps</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>8.15 Mbps &#128315;6.44x</small></td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>17.75 Mbps &#128315;9.26x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>21.22 Mbps &#128315;10.98x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>591.71K/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>275.12K/s &#128315;2.15x</small></td>
  </tr>
  <tr>
    <td rowspan="2">TOTP-SHA1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>589.1K/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>otp</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>270.63K/s &#128315;2.18x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v1</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.39M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>3.67M/s &#128315;2.28x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v4</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>3.03M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>█████████░░░░░░░</code> <br> <small>1.76M/s &#128315;1.72x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v5</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.13M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>██░░░░░░░░░░░░░░</code> <br> <small>136.43K/s &#128315;8.3x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v6</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>8.26M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>████░░░░░░░░░░░░</code> <br> <small>2.31M/s &#128315;3.58x</small></td>
  </tr>
  <tr>
    <td rowspan="2">UUID v7</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.95M/s</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>uuid</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>1.27M/s &#128315;2.33x</small></td>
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
    <td><code>████████████████</code> <br> <small><b>1.13 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.96 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>72.83 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2379.37 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███████░░░░░░░░░</code> <br> <small>2.51 ms &#128315;2.22x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>25.7 ms &#128315;1.98x</small></td>
    <td><code>█████████░░░░░░░</code> <br> <small>130.53 ms &#128315;1.79x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td rowspan="2">bcrypt</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>1.63 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>12.73 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>203.11 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1627.3 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>bcrypt</td>
    <td><code>████████████░░░░</code> <br> <small>2.17 ms &#128315;1.34x</small></td>
    <td><code>████████████░░░░</code> <br> <small>16.87 ms &#128315;1.33x</small></td>
    <td><code>████████████░░░░</code> <br> <small>269.12 ms &#128315;1.33x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td rowspan="3">PBKDF2-HMAC-SHA256</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>0.52 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>6.06 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>101.47 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>1212.69 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>PointyCastle</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>2.37 ms &#128315;4.58x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>70.89 ms &#128315;11.69x</small></td>
    <td><code>█░░░░░░░░░░░░░░░</code> <br> <small>1181.58 ms &#128315;11.64x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████████░░░░</code> <br> <small>0.71 ms &#128315;1.37x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>21.25 ms &#128315;3.5x</small></td>
    <td><code>█████░░░░░░░░░░░</code> <br> <small>353.13 ms &#128315;3.48x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>Argon2i</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.44 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>17.05 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>219.54 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2408.45 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>Argon2d</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.35 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.95 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>213.21 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2400.36 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td rowspan="3">Argon2id</td>
    <td>hashlib</td>
    <td><code>████████████████</code> <br> <small><b>2.36 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>16.93 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>212.51 ms</b> &#127775;</small></td>
    <td><code>████████████████</code> <br> <small><b>2392.92 ms</b> &#127775;</small></td>
  </tr>
  <tr>
    <td>argon2</td>
    <td><code>███░░░░░░░░░░░░░</code> <br> <small>10.9 ms &#128315;4.62x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>46.27 ms &#128315;2.73x</small></td>
    <td><code>██████░░░░░░░░░░</code> <br> <small>555.52 ms &#128315;2.61x</small></td>
    <td>-</td>
  </tr>
  <tr>
    <td>cryptography</td>
    <td><code>████████░░░░░░░░</code> <br> <small>4.69 ms &#128315;1.99x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>33.85 ms &#128315;2x</small></td>
    <td><code>████████░░░░░░░░</code> <br> <small>425.59 ms &#128315;2x</small></td>
    <td>-</td>
  </tr>
</tbody>
</table>

> All benchmarks are done on _AMD Ryzen 7 5800X_ CPU + _3200MHz_ RAM using compiled _exe_
>
> Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"
