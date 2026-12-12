module EfficientSort

export quick_sort!, merge_sort, heap_sort!, red_black_tree_sort

mutable struct RedBlackNode
    key::Int
    count::Int
    color::Bool
    left::Union{Nothing, RedBlackNode}
    right::Union{Nothing, RedBlackNode}

    RedBlackNode(value::Int) = new(value, 1, true, nothing, nothing)
end

quick_sort!(arr::Union{Nothing, Vector}) = nothing

merge_sort(arr::Union{Nothing, Vector}) = nothing

heap_sort!(arr::Union{Nothing, Vector}) = nothing

red_black_tree_sort(arr::Union{Nothing, Vector}) = nothing

# Test-visible internal steps; true denotes a red incoming link.
heap_build!(arr::Vector) = nothing

sift_down!(arr::Vector, n::Int, root::Int) = nothing

llrb_insert(node::Union{Nothing, RedBlackNode}, value::Int) = nothing

append_in_order!(node::Union{Nothing, RedBlackNode}, result::Vector) = nothing

end # module EfficientSort
