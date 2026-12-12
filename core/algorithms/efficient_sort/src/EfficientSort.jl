"""
    EfficientSort

Ordenamientos por comparación del módulo 08 (spec `08_Efficient_Sort.md`).

Contrato: una entrada ausente se representa con `nothing` y devuelve `nothing`; una
entrada vacía devuelve una secuencia vacía presente. No se lanzan excepciones para
validar las entradas.

Propiedad de la salida:

  - `quick_sort!` y `heap_sort!` ordenan in-place y devuelven la misma secuencia,
    incluso para cero o un elemento.
  - `merge_sort` y `red_black_tree_sort` devuelven una secuencia nueva sin modificar
    la entrada, incluso para cero o un elemento.

Costes: quick es Hoare con pivote central, `O(n log n)` en promedio y `O(n^2)` en el
peor caso, con pila `O(log n)` porque solo recurre la partición menor; merge es
`O(n log n)` en todos los casos, estable y con buffer auxiliar `O(n)`; heap es
`O(n log n)` con `O(1)` auxiliar sobre el vector mutable y construcción bottom-up
`O(n)`; el árbol rojo-negro LLRB 2-3 construye en `O(n log(d + 1))` y emite en
`Θ(n)` repitiendo el contador de cada clave.

Adaptación idiomática: Julia indexa desde 1, así que las particiones se expresan con
`1 <= lo <= hi <= length(arr)` y `sift_down!(arr, n, root)` usa una raíz 1-based con
hijos `2root` y `2root + 1`, dentro del heap activo `arr[1:n]`. La raíz `1` es la
posición del máximo, no la `0` del pseudocódigo.

Adaptación de tipos: `Vector` sin parámetro de tipo acepta cualquier vector de
enteros; el dominio son los enteros representables por `Int`.
"""
module EfficientSort

export quick_sort!, merge_sort, heap_sort!, red_black_tree_sort

"""
Nodo propio del módulo.

`color` es el enlace entrante: `true` es rojo y `false` es negro. `count` es la
multiplicidad de la clave, no el tamaño del subárbol.
"""
mutable struct RedBlackNode
    key::Int
    count::Int
    color::Bool
    left::Union{Nothing, RedBlackNode}
    right::Union{Nothing, RedBlackNode}

    RedBlackNode(value::Int) = new(value, 1, true, nothing, nothing)
end

# ===== Quick Sort: Hoare con pivote central =====

"""
    _partition!(arr, lo, hi) -> Int

Partición de Hoare sobre `arr[lo:hi]`. Devuelve una frontera `j` con
`lo <= j < hi`, no la posición final del pivote.
"""
function _partition!(arr::AbstractVector, lo::Int, hi::Int)
    pivot = arr[lo + ((hi - lo) >> 1)]
    i = lo
    j = hi
    while true
        while i < hi && arr[i] < pivot
            i += 1
        end
        while j > lo && arr[j] > pivot
            j -= 1
        end
        i >= j && return j
        arr[i], arr[j] = arr[j], arr[i]
        i += 1
        j -= 1
    end
end

"""
    _quick_sort!(arr, lo, hi)

Recurre solo la partición menor e itera la mayor: pila `O(log n)`.
"""
function _quick_sort!(arr::AbstractVector, lo::Int, hi::Int)
    while lo < hi
        p = _partition!(arr, lo, hi)
        if p - lo < hi - p - 1
            _quick_sort!(arr, lo, p)
            lo = p + 1
        else
            _quick_sort!(arr, p + 1, hi)
            hi = p
        end
    end
    return arr
end

"""
    quick_sort!(arr::Union{Nothing, Vector}) -> Union{Nothing, Vector}

Ordena in-place y devuelve la misma secuencia. Una entrada ausente devuelve ausencia.
"""
function quick_sort!(arr::Union{Nothing, Vector})
    arr === nothing && return nothing
    length(arr) <= 1 && return arr
    return _quick_sort!(arr, 1, length(arr))
end

# ===== Merge Sort: división a la mitad y fusión estable =====

"""
    _merge(left, right) -> Vector

Fusiona dos secuencias ordenadas. La izquierda gana en igualdad: fusión estable.
"""
function _merge(left::AbstractVector, right::AbstractVector)
    result = similar(left, length(left) + length(right))
    i = 1
    j = 1
    k = 1
    while i <= length(left) && j <= length(right)
        if left[i] <= right[j]
            result[k] = left[i]
            i += 1
        else
            result[k] = right[j]
            j += 1
        end
        k += 1
    end
    while i <= length(left)
        result[k] = left[i]
        i += 1
        k += 1
    end
    while j <= length(right)
        result[k] = right[j]
        j += 1
        k += 1
    end
    return result
end

"""
    _merge_sort_copy(arr) -> Vector

Reconstruye la secuencia por niveles. La copia base cubre los tamaños cero y uno, así
que el resultado nunca comparte contenedor con la entrada.
"""
function _merge_sort_copy(arr::AbstractVector)
    length(arr) <= 1 && return copy(arr)
    mid = length(arr) >> 1
    return _merge(_merge_sort_copy(arr[1:mid]), _merge_sort_copy(arr[(mid + 1):end]))
end

"""
    merge_sort(arr::Union{Nothing, Vector}) -> Union{Nothing, Vector}

Devuelve una secuencia nueva y preserva la entrada, incluso para cero o un elemento.
"""
function merge_sort(arr::Union{Nothing, Vector})
    arr === nothing && return nothing
    return _merge_sort_copy(arr)
end

# ===== Heap Sort: max-heap plano con sift_down iterativo =====

"""
    _sift_down!(arr, n, root)

Sift-down iterativo sobre el heap activo `arr[1:n]`; requiere `1 <= root <= n`.
"""
function _sift_down!(arr::AbstractVector, n::Int, root::Int)
    half = n >> 1
    while root <= half
        largest = root
        left = 2 * root
        if arr[left] > arr[largest]
            largest = left
        end
        if left + 1 <= n && arr[left + 1] > arr[largest]
            largest = left + 1
        end
        largest == root && return arr
        arr[root], arr[largest] = arr[largest], arr[root]
        root = largest
    end
    return arr
end

"""
    heap_build!(arr::Union{Nothing, Vector}) -> Union{Nothing, Vector}

Construcción bottom-up en `O(n)` sobre el vector recibido; devuelve la misma secuencia
para que la prueba pueda verificar el heap tras cada extracción. Una entrada ausente
devuelve ausencia.
"""
function heap_build!(arr::Union{Nothing, Vector})
    arr === nothing && return nothing
    n = length(arr)
    for i in (n >> 1):-1:1
        _sift_down!(arr, n, i)
    end
    return arr
end

"""
    sift_down!(arr, n, root) -> Union{Nothing, Vector}

Repara el subárbol con raíz `root` dentro del heap activo `arr[1:n]`.

Requiere `1 <= root <= n <= length(arr)`. Una llamada inválida devuelve `nothing` sin
mutar el vector.
"""
function sift_down!(arr::Union{Nothing, Vector}, n::Int, root::Int)
    if arr === nothing || n <= 0 || n > length(arr) || root < 1 || root > n
        return nothing
    end
    _sift_down!(arr, n, root)
    return arr
end

"""
    heap_sort!(arr::Union{Nothing, Vector}) -> Union{Nothing, Vector}

Max-heap plano. Ordena in-place y devuelve la misma secuencia. Una entrada ausente
devuelve ausencia.
"""
function heap_sort!(arr::Union{Nothing, Vector})
    arr === nothing && return nothing
    length(arr) <= 1 && return arr
    heap_build!(arr)
    for last in length(arr):-1:2
        arr[1], arr[last] = arr[last], arr[1]
        _sift_down!(arr, last - 1, 1)
    end
    return arr
end

# ===== Red-Black Tree Sort: LLRB 2-3 con contador =====

# `nothing` es la hoja conceptual negra: `_is_red` es falso y no se leen campos.
_is_red(node::Union{Nothing, RedBlackNode}) = node !== nothing && node.color

"""
    _rotate_left!(node) -> RedBlackNode

Rotación izquierda; transfiere el color del enlace y devuelve la nueva raíz del
subárbol.
"""
function _rotate_left!(node::RedBlackNode)
    child = node.right
    node.right = child.left
    child.left = node
    child.color = node.color
    node.color = true
    return child
end

"""
    _rotate_right!(node) -> RedBlackNode

Rotación derecha; transfiere el color del enlace y devuelve la nueva raíz del
subárbol.
"""
function _rotate_right!(node::RedBlackNode)
    child = node.left
    node.left = child.right
    child.right = node
    child.color = node.color
    node.color = true
    return child
end

"""
    _flip_colors!(node)

Cambia el color del nodo y de sus dos hijos rojos.
"""
function _flip_colors!(node::RedBlackNode)
    node.color = !node.color
    node.left.color = !node.left.color
    node.right.color = !node.right.color
    return node
end

"""
    llrb_insert(node, value) -> RedBlackNode

Inserta reparando con las tres reglas en orden: girar a la izquierda si hay un enlace
rojo a la derecha, girar a la derecha si hay dos rojos seguidos a la izquierda y
cambiar colores si ambos hijos son rojos. Puede devolver una raíz roja; la inserción
completa la ennegrece.
"""
function llrb_insert(node::Union{Nothing, RedBlackNode}, value::Int)
    if node === nothing
        return RedBlackNode(value)
    end
    if value < node.key
        node.left = llrb_insert(node.left, value)
    elseif value > node.key
        node.right = llrb_insert(node.right, value)
    else
        node.count += 1
    end
    if _is_red(node.right) && !_is_red(node.left)
        node = _rotate_left!(node)
    end
    if _is_red(node.left) && _is_red(node.left.left)
        node = _rotate_right!(node)
    end
    if _is_red(node.left) && _is_red(node.right)
        _flip_colors!(node)
    end
    return node
end

"""
    append_in_order!(node, result) -> Vector

Recorre in-order y añade cada clave `count` veces. La emisión completa cuesta `Θ(n)`.
"""
function append_in_order!(node::Union{Nothing, RedBlackNode}, result::Vector)
    node === nothing && return result
    append_in_order!(node.left, result)
    for _ in 1:node.count
        push!(result, node.key)
    end
    append_in_order!(node.right, result)
    return result
end

"""
    red_black_tree_sort(arr::Union{Nothing, Vector}) -> Union{Nothing, Vector}

Inserta en un LLRB con contador, recorre in-order y devuelve una secuencia nueva.
"""
function red_black_tree_sort(arr::Union{Nothing, Vector})
    arr === nothing && return nothing
    root = nothing
    for value in arr
        root = llrb_insert(root, value)
        root.color = false
    end
    return append_in_order!(root, Int[])
end

end # module EfficientSort
