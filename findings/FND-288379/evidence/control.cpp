// control.cpp — matched control for ASK-026918.
//
// Reproduces SharedStackItem (src/script/interpreter.cpp L475-527) and the
// nine stack-manipulation opcode bodies of EvalScriptImpl (L828-993) at
// bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0, plus
// OP_IFDUP (L889-898), which shares the same local-copy pattern.
//
// Mode 1 (counting): the ownership handle is Counted<T>, a drop-in stand-in
//   for std::shared_ptr<const Data> with the same semantics (copy = one
//   increment, move = transfer with no count operation, destruction of a
//   non-null handle = one decrement). The opcode bodies are verbatim from
//   the pinned file, so the counted operations are the code's own operations.
// Mode 2 (disassembly): the same bodies instantiated with std::shared_ptr,
//   compiled -O2, disassembled, to confirm each counted copy/release maps to
//   a real atomic operation (or a single out-of-line release call).
//
// The matched control: every opcode runs twice, as written and with
// std::move added at the push/insert, differing in that one variable only.
// The error branches (set_error) are simplified to returns: the seeded
// stacks satisfy every size precondition, so those branches are unreachable.

#include <array>
#include <cstdint>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <vector>

using valtype = std::vector<uint8_t>;
inline constexpr unsigned int MAX_SCRIPT_ELEMENT_SIZE = 520; // script.h L34

static bool CastToBoolBytes(const valtype& v)
{
    for (unsigned char b : v) if (b != 0) return true;
    return false;
}

// ---------- counting handle: stands in for std::shared_ptr<const Data> ----------

struct Ops { long copies = 0, moves = 0, releases = 0; };
inline Ops g_ops;

template <typename T>
class Counted
{
    struct Impl { T value; long count; };
    Impl* p;
    explicit Counted(Impl* q) : p(q) {}

public:
    Counted() noexcept : p(nullptr) {}
    Counted(const Counted& o) noexcept : p(o.p) { if (p) { ++g_ops.copies; ++p->count; } }
    Counted(Counted&& o) noexcept : p(o.p) { if (p) ++g_ops.moves; o.p = nullptr; }
    Counted& operator=(const Counted& o) noexcept
    {
        if (this != &o) {
            if (p) { ++g_ops.releases; if (--p->count == 0) delete p; }
            p = o.p;
            if (p) { ++g_ops.copies; ++p->count; }
        }
        return *this;
    }
    Counted& operator=(Counted&& o) noexcept
    {
        if (this != &o) {
            if (p) { ++g_ops.releases; if (--p->count == 0) delete p; }
            p = o.p; o.p = nullptr;
        }
        return *this;
    }
    ~Counted() { if (p) { ++g_ops.releases; if (--p->count == 0) delete p; } }
    T& operator*() const noexcept { return p->value; }
    T* operator->() const noexcept { return &p->value; }
    explicit operator bool() const noexcept { return p != nullptr; }
    template <typename... Args>
    static Counted make(Args&&... args)
    {
        return Counted(new Impl{T{std::forward<Args>(args)...}, 1});
    }
};

// ---------- item type, templated on the ownership handle ----------

struct RealTag {};
struct CountedTag {};

template <typename Tag, typename T> struct HandleOf;
template <typename T> struct HandleOf<RealTag, T> { using type = std::shared_ptr<T>; };
template <typename T> struct HandleOf<CountedTag, T> { using type = Counted<T>; };

template <typename Tag, typename T, typename U>
auto make_owned(U&& v)
{
    if constexpr (std::is_same_v<Tag, RealTag>) return std::make_shared<T>(std::forward<U>(v));
    else return Counted<T>::make(std::forward<U>(v));
}

// SharedStackItem's shape, from L475-527, templated on the handle.
template <typename Tag>
struct ItemT
{
    struct Memo {
        const bool is_true;
        std::array<valtype, 3> hashes{};
    };
    struct Data {
        const valtype bytes;
        const std::unique_ptr<Memo> memo;
        explicit Data(valtype&& vch)
            : bytes{std::move(vch)},
              memo{bytes.size() > MAX_SCRIPT_ELEMENT_SIZE ? new Memo{.is_true = CastToBoolBytes(bytes)} : nullptr} {}
    };
    typename HandleOf<Tag, const Data>::type m_data;
    explicit ItemT(valtype vch) : m_data{make_owned<Tag, const Data>(std::move(vch))} {}
    const valtype& bytes() const { return m_data->bytes; }
    // mirrors friend CastToBool (L512-515); memo is always null for small items
    bool truth() const { return m_data->memo ? m_data->memo->is_true : CastToBoolBytes(m_data->bytes); }
};

// ---------- stacktop / popstack, verbatim from L72-80 ----------

#define stacktop(i) (stack.at(size_t(int64_t(stack.size()) + int64_t{i})))

template <typename Item>
static inline void popstack(std::vector<Item>& stack)
{
    if (stack.empty())
        throw std::runtime_error("popstack(): stack empty");
    stack.pop_back();
}

// stand-in for CScriptNum(stacktop(-1), fRequireMinimal).getint():
// the driver seeds the operand as one minimal big-endian byte.
template <typename Item>
static int operand_int(std::vector<Item>& stack)
{
    const valtype& v = stacktop(-1).bytes();
    return v.empty() ? 0 : int(v.back());
}

// ---------- the nine opcodes as written (verbatim bodies, error branches simplified) ----------

// L828-838
template <typename Item>
void op_2dup_as_written(std::vector<Item>& stack)
{
    // (x1 x2 -- x1 x2 x1 x2)
    if (stack.size() < 2) return;
    Item vch1 = stacktop(-2);
    Item vch2 = stacktop(-1);
    stack.push_back(vch1);
    stack.push_back(vch2);
}

// L840-852
template <typename Item>
void op_3dup_as_written(std::vector<Item>& stack)
{
    // (x1 x2 x3 -- x1 x2 x3 x1 x2 x3)
    if (stack.size() < 3) return;
    Item vch1 = stacktop(-3);
    Item vch2 = stacktop(-2);
    Item vch3 = stacktop(-1);
    stack.push_back(vch1);
    stack.push_back(vch2);
    stack.push_back(vch3);
}

// L854-864
template <typename Item>
void op_2over_as_written(std::vector<Item>& stack)
{
    // (x1 x2 x3 x4 -- x1 x2 x3 x4 x1 x2)
    if (stack.size() < 4) return;
    Item vch1 = stacktop(-4);
    Item vch2 = stacktop(-3);
    stack.push_back(vch1);
    stack.push_back(vch2);
}

// L866-877
template <typename Item>
void op_2rot_as_written(std::vector<Item>& stack)
{
    // (x1 x2 x3 x4 x5 x6 -- x3 x4 x5 x6 x1 x2)
    if (stack.size() < 6) return;
    Item vch1 = stacktop(-6);
    Item vch2 = stacktop(-5);
    stack.erase(stack.end()-6, stack.end()-4);
    stack.push_back(vch1);
    stack.push_back(vch2);
}

// L889-898 (OP_IFDUP: same pattern, not among the nine named)
template <typename Item>
void op_ifdup_as_written(std::vector<Item>& stack)
{
    // (x - 0 | x x)
    if (stack.size() < 1) return;
    Item vch = stacktop(-1);
    if (vch.truth())
        stack.push_back(vch);
}

// matched control for OP_IFDUP: same body, std::move at the push
template <typename Item>
void op_ifdup_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 1) return;
    Item vch = stacktop(-1);
    if (vch.truth())
        stack.push_back(std::move(vch));
}

// L917-925
template <typename Item>
void op_dup_as_written(std::vector<Item>& stack)
{
    // (x -- x x)
    if (stack.size() < 1) return;
    Item vch = stacktop(-1);
    stack.push_back(vch);
}

// L936-944
template <typename Item>
void op_over_as_written(std::vector<Item>& stack)
{
    // (x1 x2 -- x1 x2 x1)
    if (stack.size() < 2) return;
    Item vch = stacktop(-2);
    stack.push_back(vch);
}

// L946-962, OP_PICK arm (the shared case label; OP_ROLL's erase is the next function)
template <typename Item>
void op_pick_as_written(std::vector<Item>& stack)
{
    // (xn ... x2 x1 x0 n - xn ... x2 x1 x0 xn)
    if (stack.size() < 2) return;
    int n = operand_int(stack);
    popstack(stack);
    if (n < 0 || n >= (int)stack.size()) return;
    Item vch = stacktop(-n-1);
    stack.push_back(vch);
}

// L946-962, OP_ROLL arm
template <typename Item>
void op_roll_as_written(std::vector<Item>& stack)
{
    // (xn ... x2 x1 x0 n - ... x2 x1 x0 xn)
    if (stack.size() < 2) return;
    int n = operand_int(stack);
    popstack(stack);
    if (n < 0 || n >= (int)stack.size()) return;
    Item vch = stacktop(-n-1);
    stack.erase(stack.end()-n-1);
    stack.push_back(vch);
}

// L985-993
template <typename Item>
void op_tuck_as_written(std::vector<Item>& stack)
{
    // (x1 x2 -- x2 x1 x2)
    if (stack.size() < 2) return;
    Item vch = stacktop(-1);
    stack.insert(stack.end()-2, vch);
}

// ---------- the matched control: same bodies, std::move at the push/insert ----------

template <typename Item>
void op_2dup_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 2) return;
    Item vch1 = stacktop(-2);
    Item vch2 = stacktop(-1);
    stack.push_back(std::move(vch1));
    stack.push_back(std::move(vch2));
}

template <typename Item>
void op_3dup_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 3) return;
    Item vch1 = stacktop(-3);
    Item vch2 = stacktop(-2);
    Item vch3 = stacktop(-1);
    stack.push_back(std::move(vch1));
    stack.push_back(std::move(vch2));
    stack.push_back(std::move(vch3));
}

template <typename Item>
void op_2over_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 4) return;
    Item vch1 = stacktop(-4);
    Item vch2 = stacktop(-3);
    stack.push_back(std::move(vch1));
    stack.push_back(std::move(vch2));
}

template <typename Item>
void op_2rot_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 6) return;
    Item vch1 = std::move(stacktop(-6));
    Item vch2 = std::move(stacktop(-5));
    stack.erase(stack.end()-6, stack.end()-4);
    stack.push_back(std::move(vch1));
    stack.push_back(std::move(vch2));
}

template <typename Item>
void op_dup_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 1) return;
    Item vch = stacktop(-1);
    stack.push_back(std::move(vch));
}

template <typename Item>
void op_over_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 2) return;
    Item vch = stacktop(-2);
    stack.push_back(std::move(vch));
}

template <typename Item>
void op_pick_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 2) return;
    int n = operand_int(stack);
    popstack(stack);
    if (n < 0 || n >= (int)stack.size()) return;
    Item vch = stacktop(-n-1);
    stack.push_back(std::move(vch));
}

template <typename Item>
void op_roll_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 2) return;
    int n = operand_int(stack);
    popstack(stack);
    if (n < 0 || n >= (int)stack.size()) return;
    Item vch = std::move(stacktop(-n-1));
    stack.erase(stack.end()-n-1);
    stack.push_back(std::move(vch));
}

template <typename Item>
void op_tuck_fixed(std::vector<Item>& stack)
{
    if (stack.size() < 2) return;
    Item vch = stacktop(-1);
    stack.insert(stack.end()-2, std::move(vch));
}

// ---------- driver ----------

template <typename Item>
void seed_and_run(void (*fn)(std::vector<Item>&), const std::vector<uint8_t>& seed,
                  std::vector<uint8_t>& out, Ops& ops)
{
    std::vector<Item> stack;
    stack.reserve(seed.size() + 8); // no reallocation noise: capacity never runs out
    for (uint8_t b : seed) stack.emplace_back(valtype{b});
    g_ops = {};
    fn(stack);
    ops = g_ops;
    out.clear();
    for (const Item& it : stack) out.push_back(it.bytes().empty() ? 0 : it.bytes().front());
}

template <typename Tag>
void run_suite(const char* label)
{
    using Item = ItemT<Tag>;
    printf("== %s ==\n", label);
    printf("%-10s %-12s %-8s %-8s %-8s %-6s %s\n", "opcode", "variant", "copies", "moves", "releases", "atom", "result");
    struct Row { const char* name; const char* variant; void (*fn)(std::vector<Item>&); std::vector<uint8_t> seed; std::vector<uint8_t> expect; };
    const std::vector<Row> rows = {
        {"OP_DUP",   "as_written", op_dup_as_written, {0x11}, {0x11, 0x11}},
        {"OP_DUP",   "fixed",      op_dup_fixed,      {0x11}, {0x11, 0x11}},
        {"OP_2DUP",  "as_written", op_2dup_as_written,{0x11, 0x12}, {0x11, 0x12, 0x11, 0x12}},
        {"OP_2DUP",  "fixed",      op_2dup_fixed,     {0x11, 0x12}, {0x11, 0x12, 0x11, 0x12}},
        {"OP_3DUP",  "as_written", op_3dup_as_written,{0x11, 0x12, 0x13}, {0x11, 0x12, 0x13, 0x11, 0x12, 0x13}},
        {"OP_3DUP",  "fixed",      op_3dup_fixed,     {0x11, 0x12, 0x13}, {0x11, 0x12, 0x13, 0x11, 0x12, 0x13}},
        {"OP_2OVER", "as_written", op_2over_as_written,{0x11, 0x12, 0x13, 0x14}, {0x11, 0x12, 0x13, 0x14, 0x11, 0x12}},
        {"OP_2OVER", "fixed",      op_2over_fixed,    {0x11, 0x12, 0x13, 0x14}, {0x11, 0x12, 0x13, 0x14, 0x11, 0x12}},
        {"OP_2ROT",  "as_written", op_2rot_as_written,{0x11, 0x12, 0x13, 0x14, 0x15, 0x16}, {0x13, 0x14, 0x15, 0x16, 0x11, 0x12}},
        {"OP_2ROT",  "fixed",      op_2rot_fixed,     {0x11, 0x12, 0x13, 0x14, 0x15, 0x16}, {0x13, 0x14, 0x15, 0x16, 0x11, 0x12}},
        {"OP_OVER",  "as_written", op_over_as_written,{0x11, 0x12}, {0x11, 0x12, 0x11}},
        {"OP_OVER",  "fixed",      op_over_fixed,     {0x11, 0x12}, {0x11, 0x12, 0x11}},
        {"OP_PICK",  "as_written", op_pick_as_written,{0x11, 0x12, 0x13, 0x14, 0x02}, {0x11, 0x12, 0x13, 0x14, 0x12}},
        {"OP_PICK",  "fixed",      op_pick_fixed,     {0x11, 0x12, 0x13, 0x14, 0x02}, {0x11, 0x12, 0x13, 0x14, 0x12}},
        {"OP_ROLL",  "as_written", op_roll_as_written,{0x11, 0x12, 0x13, 0x14, 0x02}, {0x11, 0x13, 0x14, 0x12}},
        {"OP_ROLL",  "fixed",      op_roll_fixed,     {0x11, 0x12, 0x13, 0x14, 0x02}, {0x11, 0x13, 0x14, 0x12}},
        {"OP_TUCK",  "as_written", op_tuck_as_written,{0x11, 0x12}, {0x12, 0x11, 0x12}},
        {"OP_TUCK",  "fixed",      op_tuck_fixed,     {0x11, 0x12}, {0x12, 0x11, 0x12}},
        {"OP_IFDUP", "as_written", op_ifdup_as_written,{0x11}, {0x11, 0x11}},
        {"OP_IFDUP", "fixed",      op_ifdup_fixed,     {0x11}, {0x11, 0x11}},
    };
    for (const Row& r : rows) {
        std::vector<uint8_t> out;
        Ops ops;
        seed_and_run(r.fn, r.seed, out, ops);
        bool shape_ok = (out == r.expect);
        printf("%-10s %-12s %-8lu %-8lu %-8lu %-6lu %s\n",
               r.name, r.variant, ops.copies, ops.moves, ops.releases,
               ops.copies + ops.releases, shape_ok ? "shape ok" : "SHAPE MISMATCH");
        if (!shape_ok) {
            printf("   seed:"); for (uint8_t b : r.seed) printf(" %02x", b);
            printf("\n   got:");  for (uint8_t b : out) printf(" %02x", b);
            printf("\n   want:"); for (uint8_t b : r.expect) printf(" %02x", b);
            printf("\n");
        }
    }
}

int main()
{
#ifndef DISASM_BUILD
    run_suite<CountedTag>("counted handle (Counted<T> standing in for std::shared_ptr<const Data>)");
    printf("\nstatic checks:\n");
    printf("  is_nothrow_move_constructible ItemT<RealTag>: %d (interpreter.cpp L527 asserts the same for SharedStackItem)\n",
           int(std::is_nothrow_move_constructible_v<ItemT<RealTag>>));
#else
    run_suite<RealTag>("real std::shared_ptr instantiation (emitted for disassembly)");
#endif
    return 0;
}
