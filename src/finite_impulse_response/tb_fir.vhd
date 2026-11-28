library ieee;
  use ieee.std_logic_1164.all;

entity tb_fir is
end entity tb_fir;

architecture tb of tb_fir is

  component fir is
    port (
      clk        : in    std_logic;
      reset      : in    std_logic;
      coef_in    : in    std_logic_vector(7 downto 0);
      coef_addr  : in    std_logic_vector(2 downto 0);
      coef_we    : in    std_logic_vector(0 downto 0);
      data_in    : in    std_logic_vector(7 downto 0);
      data_valid : in    std_logic;
      data_ready : out   std_logic;
      data_out   : out   std_logic_vector(18 downto 0);
      out_valid  : out   std_logic
    );
  end component fir;

  signal clk        : std_logic;
  signal reset      : std_logic;
  signal coef_in    : std_logic_vector(7 downto 0);
  signal coef_addr  : std_logic_vector(2 downto 0);
  signal coef_we    : std_logic_vector(0 downto 0);
  signal data_in    : std_logic_vector(7 downto 0);
  signal data_valid : std_logic;
  signal data_ready : std_logic;
  signal data_out   : std_logic_vector(18 downto 0);
  signal out_valid  : std_logic;

  constant tb_period : time := 10 ns;

  signal tb_clock         : std_logic := '0';
  signal simulation_ended : std_logic := '0';

begin

  dut : component fir
    port map (
      clk        => clk,
      reset      => reset,
      coef_in    => coef_in,
      coef_addr  => coef_addr,
      coef_we    => coef_we,
      data_in    => data_in,
      data_valid => data_valid,
      data_ready => data_ready,
      data_out   => data_out,
      out_valid  => out_valid
    );

  -- Clock generation
  tb_clock <= not tb_clock after tb_period / 2 when simulation_ended /= '1' else
              '0';

  clk <= tb_clock;

  stimuli : process is
  begin

    coef_in    <= (others => '0');
    coef_addr  <= (others => '0');
    coef_we    <= (others => '0');
    data_in    <= (others => '0');
    data_valid <= '0';

    -- Reset generation
    reset <= '1';
    wait for 5 * tb_period;

    reset   <= '0';
    coef_we <= "1";

    coef_in   <= "00000000";
    coef_addr <= "000";
    wait for tb_period;

    coef_in   <= "00000001";
    coef_addr <= "001";
    wait for tb_period;

    coef_in   <= "00000010";
    coef_addr <= "010";
    wait for tb_period;

    coef_in   <= "00000011";
    coef_addr <= "011";
    wait for tb_period;

    coef_in   <= "00000100";
    coef_addr <= "100";
    wait for tb_period;

    coef_in   <= "00000101";
    coef_addr <= "101";
    wait for tb_period;

    coef_in   <= "00000110";
    coef_addr <= "110";
    wait for tb_period;

    coef_in   <= "00000111";
    coef_addr <= "111";
    wait for tb_period;

    coef_we <= "0";
    wait for tb_period;

    wait for 100 * tb_period;

    -- Stop the clock and hence terminate the simulation
    simulation_ended <= '1';
    wait;

  end process stimuli;

end architecture tb;
