using Test

include(joinpath(@__DIR__, "..", "src", "EfficientSort.jl"))
using .EfficientSort

@testset "EfficientSort Tests" begin
    include(joinpath(@__DIR__, "efficient_sort_tests.jl"))
end
