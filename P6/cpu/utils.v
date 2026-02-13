module utils();
    //注意：一定先把位宽改成你所需要的位宽再使用这些函数！

    // 计算前导0个数
    function [31:0] lead0;
    input [31:0] x;
    integer i;
    begin
        lead0=0;
        for(i=31;i>=0;i=i-1)begin
            if(x[i]==0) lead0=lead0+1;
            else i=-1;
        end
    end
    endfunction

    // 计算前导1个数
    function [31:0] lead1;
    input [31:0] x;
    integer i;
    begin
        lead1=0;
        for(i=31;i>=0;i=i-1)begin
            if(x[i]==1) lead1=lead1+1;
            else i=-1;
        end
    end
    endfunction

    // 计算后导0个数
    function [31:0] trail0;
    input [31:0] x;
    integer i;
    begin
        trail0=0;
        for(i=0;i<=31;i=i+1)begin
            if(x[i]==0) trail0=trail0+1;
            else i=32;
        end
    end
    endfunction

    // 计算后导1个数
    function [31:0] trail1;
    input [31:0] x;
    integer i;
    begin
        trail1=0;
        for(i=0;i<=31;i=i+1)begin
            if(x[i]==1) trail1=trail1+1;
            else i=32;
        end
    end
    endfunction

    // 统计0的个数
    function [31:0] cnt0;
    input [31:0] x;
    integer i;
    begin
        cnt0=0;
        for(i=0;i<=31;i=i+1)begin
            cnt0=cnt0+!x[i];
        end
    end
    endfunction

    // 统计1的个数
    function [31:0] cnt1;
    input [31:0] x;
    integer i;
    begin
        cnt1=0;
        for(i=0;i<=31;i=i+1)begin
            cnt1=cnt1+x[i];
        end
    end
    endfunction

    // 最高位1的位置
    function [31:0] highbit1;
    input [31:0] x;
    integer i;
    begin
        highbit1=32;
        for(i=31;i>=0;i=i-1)begin
            if(x[i]==1)begin
                highbit1=i;
                i=-1;
            end
        end
    end
    endfunction

    // 最高位0的位置
    function [31:0] highbit0;
    input [31:0] x;
    integer i;
    begin
        highbit0=32;
        for(i=31;i>=0;i=i-1)begin
            if(x[i]==0)begin
                highbit0=i;
                i=-1;
            end
        end
    end
    endfunction

    // 最低位1的位置
    function [31:0] lowbit1;
    input [31:0] x;
    integer i;
    begin
        lowbit1=32;
        for(i=0;i<=31;i=i+1)begin
            if(x[i]==1)begin
                lowbit1=i;
                i=32;
            end
        end
    end
    endfunction

    // 最低位0的位置
    function [31:0] lowbit0;
    input [31:0] x;
    integer i;
    begin
        lowbit0=32;
        for(i=0;i<=31;i=i+1)begin
            if(x[i]==0)begin
                lowbit0=i;
                i=32;
            end
        end
    end
    endfunction

    // 判断是否为完全平方数
    function is_square;
    input [31:0] x;
    integer i;
    begin
        is_square=0;
        for(i=0;i*i<=x;i=i+1)begin
            if(i*i==x)begin
                is_square=1;
                i=x+1;
            end
        end
    end
    endfunction

    // 不大于该数的最大完全平方数
    function [31:0] max_square;
    input [31:0] x;
    integer i;
    begin
        max_square=0;
        for(i=0; i*i<=x && i<=46340; i=i+1)begin
            max_square=i*i;
        end
    end
    endfunction

    // 判断是否为质数
    function is_prime;
    input [31:0] x;
    integer i;
    begin
        if(x < 2) is_prime = 0;
        else begin
            is_prime = 1;
            for(i=2; i*i<=x; i=i+1) begin
                if(x%i==0) begin
                    is_prime = 0;
                    i = x;
                end
            end
        end
    end
    endfunction

    // 不大于该数的最大质数
    function [31:0] max_prime;
    input [31:0] x;
    integer i, j;
    reg is_p;
    begin
        max_prime=0;
        for(i=x; i>=2; i=i-1)begin
            is_p=1;
            for(j=2; j*j<=i; j=j+1)begin
                if(i%j==0)begin
                    is_p=0;
                    j=i;
                end
            end
            if(is_p)begin
                max_prime=i;
                i=0;
            end
        end
    end
    endfunction

endmodule