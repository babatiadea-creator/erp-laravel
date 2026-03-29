# TEST RESULT - MATERIAL MUTATION API

**Date:** 2026-03-29  
**Status:** ✅ ALL TESTS PASSED

---

## 📋 Test Scenarios

### ✅ TEST 1 — IN (Stock Masuk)

**Input:**

```json
{
    "material_id": 1,
    "type": "in",
    "qty": 50
}
```

**Expected:** Stok harus bertambah  
**Result:** ✅ BERHASIL

- Mutation ID: 1
- Type: in
- Qty: 50.00
- Stock: 0 → 50
- **Stok bertambah dari 0 ke 50 ✓**

---

### ✅ TEST 2 — OUT (Stock Keluar - Qty Kecil)

**Input:**

```json
{
    "material_id": 1,
    "type": "out",
    "qty": 10
}
```

**Expected:** Stok berkurang  
**Result:** ✅ BERHASIL

- Mutation ID: 2
- Type: out
- Qty: 10.00
- Stock: 50 → 40
- **Stok berkurang dari 50 ke 40 ✓**

---

### ✅ TEST ERROR — Qty > Stok

**Input:**

```json
{
    "material_id": 1,
    "type": "out",
    "qty": 100
}
```

**Current Stock:** 40

**Expected:** Harus gagal (qty > stok)  
**Result:** ✅ BERHASIL GAGAL (sesuai harapan)

- Error: "Stok tidak mencukupi. Stok tersedia: 40.00"
- **Qty (100) > Stock (40), request ditolak ✓**

---

## 📊 Summary

| Test       | Type | Qty | Expected  | Result  |
| ---------- | ---- | --- | --------- | ------- |
| TEST 1     | IN   | 50  | Stock +50 | ✅ PASS |
| TEST 2     | OUT  | 10  | Stock -10 | ✅ PASS |
| TEST ERROR | OUT  | 100 | Reject    | ✅ PASS |

**Final Stock:** 40.00

---

## 🔍 Mutation History

| ID  | Type | Qty   | Description                     |
| --- | ---- | ----- | ------------------------------- |
| 2   | out  | 10.00 | Test OUT - Stock keluar 10 unit |
| 1   | in   | 50.00 | Test IN - Stock masuk 50 unit   |

---

## ✅ Validation Logic

The `MaterialMutationService` correctly implements:

1. **Stock IN (`type: in`):**
    - Menambahkan qty ke stock yang ada
    - Tidak ada validasi khusus

2. **Stock OUT (`type: out`):**
    - Validasi: `stock >= qty`
    - Jika `qty > stock`: throw Exception "Stok tidak mencukupi"
    - Jika valid: kurangi stock

3. **Database Transaction:**
    - Menggunakan `DB::transaction()` untuk memastikan data consistency
    - Stock dan mutation record disimpan dalam satu transaksi

---

## 🎯 Conclusion

**Material Mutation API berfungsi dengan sempurna!**

- ✅ Stock bertambah saat type = "in"
- ✅ Stock berkurang saat type = "out"
- ✅ Validasi qty > stock bekerja dengan benar
- ✅ Error handling sesuai harapan
- ✅ Database transaction memastikan data integrity
