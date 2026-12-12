# Casos de prueba de la especificación 08_Efficient_Sort.md (11 filas de la tabla).
#
# Mapa: ordenamiento y propiedad -> las cuatro operaciones (mismo contrato) ->
# un testset por fila; heap -> heap_build!/sift_down!; árbol -> llrb_insert.
# Adaptación: `absent` se representa con `nothing` (Union{Nothing, Vector}).
# Los helpers internos se acceden con `EfficientSort.` (vía A: pruebas internas).

const IN_PLACE_SORTS = [("quick_sort!", quick_sort!), ("heap_sort!", heap_sort!)]
const COPYING_SORTS = [("merge_sort", merge_sort), ("red_black_tree_sort", red_black_tree_sort)]

const unorderedInput = [12, 11, 13, 5, 6, 7]
const unorderedOutput = [5, 6, 7, 11, 12, 13]
const duplicatesInput = [4, 10, 3, 5, 1, 4]
const duplicatesOutput = [1, 3, 4, 4, 5, 10]
const allEqualInput = [5, 5, 5]
const allEqualOutput = [5, 5, 5]
const ascendingInput = [1, 2, 3, 4, 5]
const ascendingOutput = [1, 2, 3, 4, 5]
const reverseInput = [9, 8, 7, 6, 5, 4]
const reverseOutput = [4, 5, 6, 7, 8, 9]
const oddInput = [3, 1, 2]
const oddOutput = [1, 2, 3]
const evenInput = [4, 2, 1, 3]
const evenOutput = [1, 2, 3, 4]
const negativesInput = [0, -5, 7, -2, 3]
const negativesOutput = [-5, -2, 0, 3, 7]
const twoDescendingInput = [2, 1]
const twoAscendingInput = [1, 2]
const twoEqualInput = [1, 1]
const twoDescendingOutput = [1, 2]
const twoAscendingOutput = [1, 2]
const twoEqualOutput = [1, 1]
const repeatedNegativesInput = [-1, 0, -1]
const repeatedNegativesOutput = [-1, -1, 0]
const singleInput = [1]
const singleOutput = [1]
const emptyInput() = Int[]
const emptyOutput() = Int[]

function frequencies(v)
    v === nothing && return nothing
    d = Dict{Int,Int}()
    for x in v
        d[x] = get(d, x, 0) + 1
    end
    return d
end

# Ejecutor compartido: cada ejecución opera sobre una copia del fixture.
function check_sort(case, pairs)
    for (name, f) in IN_PLACE_SORTS, (input, expected) in pairs
        arr = copy(input)
        same = arr
        f(arr)
        @test arr == expected
        @test arr === same
        @test length(arr) == length(input)
        @test frequencies(arr) == frequencies(input)
    end
    for (name, f) in COPYING_SORTS, (input, expected) in pairs
        arr = copy(input)
        out = f(arr)
        @test out isa Vector
        @test out == expected
        @test out !== arr
        @test arr == input
        @test frequencies(out) == frequencies(input)
    end
end

@testset "Ordenamiento y propiedad" begin
    @testset "caso 1: secuencia desordenada" begin
        check_sort("desordenada", [(unorderedInput, unorderedOutput)])
    end
    @testset "caso 2: secuencia con duplicados" begin
        check_sort("duplicados", [(duplicatesInput, duplicatesOutput)])
    end
    @testset "caso 3: todos iguales" begin
        check_sort("iguales", [(allEqualInput, allEqualOutput)])
    end
    @testset "caso 4: ascendente" begin
        check_sort("ascendente", [(ascendingInput, ascendingOutput)])
    end
    @testset "caso 5: ordenada inversamente" begin
        check_sort("inversa", [(reverseInput, reverseOutput)])
    end
    @testset "caso 6: tamaño impar y par" begin
        check_sort("impar y par", [(oddInput, oddOutput), (evenInput, evenOutput)])
    end
    @testset "caso 7: con negativos" begin
        check_sort("negativos", [(negativesInput, negativesOutput)])
    end
    @testset "caso 8: dos elementos" begin
        check_sort("dos elementos", [(twoDescendingInput, twoDescendingOutput),
                                     (twoAscendingInput, twoAscendingOutput),
                                     (twoEqualInput, twoEqualOutput)])
    end
    @testset "caso 9: negativos repetidos" begin
        check_sort("negativos repetidos", [(repeatedNegativesInput, repeatedNegativesOutput)])
    end
    @testset "caso 10: un solo elemento y vacía" begin
        check_sort("singleton y vacía", [(singleInput, singleOutput),
                                         (emptyInput(), emptyOutput())])
    end
    @testset "caso 11: entrada ausente distinta de vacía, [0] y [-1]" begin
        for (name, f) in vcat(IN_PLACE_SORTS, COPYING_SORTS)
            @test f(nothing) === nothing
            @test f(Int[]) !== nothing
            @test f(copy([0])) !== nothing
            @test f(copy([-1])) !== nothing
        end
        @test merge_sort(Int[]) == Int[]
        @test red_black_tree_sort(Int[]) == Int[]
        @test merge_sort([0]) == [0]
        @test red_black_tree_sort([-1]) == [-1]
    end
end

heap_property(a, n) = all(a[p] >= a[c] for c in 2:n for p in (c ÷ 2,))

@testset "Heap: invariantes" begin
    for (label, input) in [("par", evenInput), ("impar", oddInput),
                           ("duplicados", duplicatesInput), ("negativos", negativesInput)]
        @testset "construcción y extracciones ($label)" begin
            arr = copy(input)
            n = length(arr)
            EfficientSort.heap_build!(arr)
            @test heap_property(arr, n)
            @test frequencies(arr) == frequencies(input)
            for last in n:-1:2
                arr[1], arr[last] = arr[last], arr[1]
                EfficientSort.sift_down!(arr, last - 1, 1)
                @test heap_property(arr, last - 1)
                @test issorted(arr[last:n])
                @test last == n || arr[last] <= arr[last + 1]
                @test all(x -> x <= arr[last], arr[1:last - 1])
            end
            @test arr == sort(input)
        end
    end
end

blacken(root) = (root === nothing || (root.color = false); root)

function check_tree(root, inserted)
    @test root !== nothing
    root === nothing && return
    @test root.color == false
    total = Ref(0)
    function walk(node, lo, hi)
        node === nothing && return 1
        @test node.count > 0
        total[] += node.count
        lo !== nothing && @test node.key > lo
        hi !== nothing && @test node.key < hi
        if node.color
            @test !(node.left !== nothing && node.left.color)
            @test !(node.right !== nothing && node.right.color)
        end
        @test !(node.right !== nothing && node.right.color)
        l = walk(node.left, lo, node.key)
        r = walk(node.right, node.key, hi)
        @test l == r
        return l + (node.color ? 0 : 1)
    end
    walk(root, nothing, nothing)
    @test total[] == length(inserted)
end

@testset "Árbol LLRB: invariantes tras cada inserción" begin
    cases = [("[1, 2] rotación izquierda", [1, 2]),
             ("[3, 2, 1] rotación derecha", [3, 2, 1]),
             ("[3, 1, 2] rotaciones combinadas", [3, 1, 2]),
             ("[1..7] propagación", [1, 2, 3, 4, 5, 6, 7]),
             ("[7..1] inversa", [7, 6, 5, 4, 3, 2, 1]),
             ("[2, 2, 1, 3, 2] contadores", [2, 2, 1, 3, 2])]
    for (label, values) in cases
        @testset "$label" begin
            root = nothing
            for (i, v) in enumerate(values)
                root = blacken(EfficientSort.llrb_insert(root, v))
                check_tree(root, values[1:i])
            end
            out = Int[]
            EfficientSort.append_in_order!(root, out)
            @test out == sort(values)
        end
    end
end
