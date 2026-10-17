library ieee;
use ieee.std_logic_1164.all;

entity tb_neander is
end tb_neander;

architecture tb of tb_neander is

    component neander
        port (clk   : in std_logic;
              reset : in std_logic;
              saida : out std_logic_vector (7 downto 0));
    end component;

    signal clk   : std_logic;
    signal reset : std_logic;
    signal saida : std_logic_vector (7 downto 0);

    constant TbPeriod : time := 10 ns;
    signal TbClock : std_logic := '0';
    signal TbSimEnded : std_logic := '0';

begin

    dut : neander
    port map (clk   => clk,
              reset => reset,
              saida => saida);

    -- Clock generation
    TbClock <= not TbClock after TbPeriod/2 when TbSimEnded /= '1' else '0';

    -- ***EDIT*** Check that clk is really your main clock signal
    clk <= TbClock;

    stimuli : process
    begin
        -- ***EDIT*** Adapt initialization as needed

        -- Reset generation
        -- ***EDIT*** Check that reset is really your reset signal
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for 100 ns;

        -- ***EDIT*** Add stimuli here
        wait for 200 * TbPeriod;

        -- Stop the clock and hence terminate the simulation
        TbSimEnded <= '1';
        wait;
    end process;

end tb;
