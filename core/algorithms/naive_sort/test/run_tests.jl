# Punto de entrada directo de glot (nombre de la especificación: run_tests).
# Se ejecuta directo con: julia --project=. test/run_tests.jl
# Pkg.test() busca test/runtests.jl, que incluye este runner.
using Test

include(joinpath(@__DIR__, "..", "src", "NaiveSort.jl"))
using .NaiveSort

@testset "Naive Sort Tests" begin
    include(joinpath(@__DIR__, "naive_sort_tests.jl"))
end
