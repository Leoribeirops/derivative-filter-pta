--####################################################################

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.STD_LOGIC_SIGNED.ALL;
USE ieee.std_logic_arith.all;
--USE work.comp_somadores.all;

ENTITY SUM_GEN IS
GENERIC (N: INTEGER:=32; K : integer  :=2);
PORT ( A,B : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
       Y   : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
      );
END SUM_GEN;
ARCHITECTURE COMP OF SUM_GEN IS
BEGIN
Y<= A + B;

END COMP;

-----------------------------------------------------------
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE ieee.std_logic_arith.all;
USE IEEE.STD_LOGIC_SIGNED.ALL;

ENTITY REG_GEN IS
GENERIC (N: INTEGER);
PORT(clock,LD, CL: IN STD_LOGIC;
     A: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
     S: OUT STD_LOGIC_VECTOR (N-1 DOWNTO 0));
END REG_GEN;

ARCHITECTURE COMP OF REG_GEN IS
SIGNAL MS: STD_LOGIC_VECTOR(N -1 DOWNTO 0);
BEGIN
PROCESS(clock,CL)
BEGIN
IF CL = '1' THEN
MS  <= (others => '0');
ELSIF (clock'event and clock='1')then
if LD ='1' then
MS <= A;
else
MS<=MS;
end if;
end if;
S<=MS;
END PROCESS;
END COMP;

--------------------------------------------------------------
library ieee;
USE IEEE.STD_LOGIC_1164.ALL;
USE ieee.std_logic_arith.all;
USE IEEE.STD_LOGIC_UNSIGNED.ALL;

ENTITY twoscompliment is
generic (N:integer:=32);
PORT ( 
           --Inputs
           A : in std_logic_vector (N-1 downto 0);
           --Outputs
           Y : out std_logic_vector (N-1 downto 0)
);
end twoscompliment;

architecture COMP of twoscompliment is
signal A_aux: STD_LOGIC_VECTOR(N-1 DOWNTO 0);
 begin
  A_aux<=(not A);
  Y <= A_aux + '1';
 end COMP;


 -------------------- File comp_gen.vhd: ----------------------
 LIBRARY ieee;
 USE ieee.std_logic_1164.all;

PACKAGE comp_gen IS

COMPONENT SUM_GEN IS
GENERIC (N: INTEGER:=32; K : integer  :=2);
--GENERIC (N: INTEGER);
PORT ( A,B : IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
       Y   : OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
      );
END COMPONENT;

COMPONENT REG_GEN IS
GENERIC (N: INTEGER);
PORT(clock,LD, CL: IN STD_LOGIC;
     A: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
     S: OUT STD_LOGIC_VECTOR (N-1 DOWNTO 0));
END COMPONENT;

COMPONENT twoscompliment is
	GENERIC (N: INTEGER:= 32);
	PORT ( 
			   --Inputs
			   A : in std_logic_vector (N-1 downto 0);
			   --Outputs
			   Y : out std_logic_vector (N-1 downto 0)
	);
END COMPONENT;

END comp_gen;

LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.std_logic_arith.all;
USE ieee.std_logic_signed.all;
--use ieee.numeric_std.all;
USE work.comp_gen.all;

ENTITY derivative_filter IS
GENERIC (N: integer := 16); -- Q7.9 format
PORT (
    reset, clk, ld_l: IN STD_LOGIC;
    X: IN STD_LOGIC_VECTOR(N-1 DOWNTO 0);
    S_DER: OUT STD_LOGIC_VECTOR(N-1 DOWNTO 0)
);
END derivative_filter;

ARCHITECTURE comportamento OF derivative_filter IS
    SIGNAL X0, X1, X2, X3, X4 : STD_LOGIC_VECTOR(N-1 DOWNTO 0);
    SIGNAL X_B0, X3_inv, X_B4, XB4_inv : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL Sum00, Sum01, FIR_part: STD_LOGIC_VECTOR(15 DOWNTO 0);
    --signal temp1 : STD_LOGIC;
	     
BEGIN
    -- Pipeline de entrada
    R0_l: REG_GEN generic map(N) port map(clk,ld_l,reset, X,X0);    
    R1_l: REG_GEN generic map(N) port map(clk,ld_l,reset,X0,X1);    
    R2_l: REG_GEN generic map(N) port map(clk,ld_l,reset,X1,X2);    
    R3_l: REG_GEN generic map(N) port map(clk,ld_l,reset,X2,X3);    
    R4_l: REG_GEN generic map(N) port map(clk,ld_l,reset,X3,X4);    
     
    -- y[n]= 1/8(2x[n]+x[n−1]−x[n−3]−2x[n−4])
    -- 2x[n]
    X_B0 <= X0(N-2 downto 0) & '0';
    inv_B3: twoscompliment generic map(16) port map(X3, X3_inv);
    X_B4 <= X4(N-2 downto 0) & '0';
    inv_B4: twoscompliment generic map(16) port map(X_B4, XB4_inv);

    -- Parte FIR: 2x[n]+x[n−1]−x[n−3]−2x[n−4]
    SUM_0: SUM_GEN generic map(N) port map(X_B0, X1, Sum00);
    SUM_1: SUM_GEN generic map(N) port map(Sum00, X3_inv, Sum01);
    SUM_2: SUM_GEN generic map(N) port map(Sum01, XB4_inv, FIR_part);
    

    S_DER <= FIR_part(N-1) & FIR_part(N-1) & FIR_part(N-1) & FIR_part(N-1 downto 3);
END comportamento;

-----------------------------------------------------