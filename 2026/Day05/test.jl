using Test

@testset "divide" begin
    @test divide(2)(1) == 0
    @test divide(1)(2) == 2
    @test divide(2)(5) == 2
    @test divide(2)(0) == 0
end
@testset "append" begin
    @test app(0)(1) == 10
    @test app(1)(1) == 11
    @test app(1)(0) == 1
    @test app(8)(12) == 128
    @test app(0)(0) == 0
end
@testset "multiply" begin
    @test mul(2)(0) == 0
    @test mul(0)(2) == 0
    @test mul(2)(2) == 4
end
@testset "Replace" begin
    @test replc(1, 2)(101) == 202
    @test replc(1, 2)(121) == 222
    @test replc(1, 2)(999) == 999
    @test replc(1, 2)(100) == 200
    @test replc(4, 2)(100) == 100
    @test replc(1, 0)(100) == 0
    @test replc(1, 0)(111) == 0
    @test replc(1, 0)(101) == 0
    @test replc(1, 0)(122) == 22
end

@testset "Oct" begin
    for i in rand(1:10000, 1000)
        @test oct(i) == parse(Int, string(i; base=8))
    end
end

@testset "backspace" begin
    @test bksp(100) == 10
    @test bksp(200) == 20
    @test bksp(999) == 99
    @test bksp(9) == 0
    @test bksp(0) == 0
end
