library ieee;
  use ieee.std_logic_1164.all;

entity tb_handshake is
end entity tb_handshake;

architecture tb of tb_handshake is

  component handshake is
    port (
      clk_sender     : in    std_logic;
      reset_sender   : in    std_logic;
      clk_receiver   : in    std_logic;
      reset_receiver : in    std_logic;
      bus_data_out   : out   std_logic_vector(7 downto 0)
    );
  end component handshake;

  signal clk_sender     : std_logic;
  signal reset_sender   : std_logic;
  signal clk_receiver   : std_logic;
  signal reset_receiver : std_logic;
  signal bus_data_out   : std_logic_vector(7 downto 0);

  constant tbperiod_sender   : time      := 25 ns; -- ***EDIT*** Put right period here
  signal   tbclock_sender    : std_logic := '0';
  constant tbperiod_receiver : time      := 50 ns; -- ***EDIT*** Put right period here
  signal   tbclock_receiver  : std_logic := '0';
  signal   tbsimended        : std_logic := '0';

begin

  dut : component handshake
    port map (
      clk_sender     => clk_sender,
      reset_sender   => reset_sender,
      clk_receiver   => clk_receiver,
      reset_receiver => reset_receiver,
      bus_data_out   => bus_data_out
    );

  -- Clock generation
  tbclock_sender   <= not tbclock_sender after tbperiod_sender / 2 when tbsimended /= '1' else
                      '0';
  tbclock_receiver <= not tbclock_receiver after tbperiod_receiver / 2 when tbsimended /= '1' else
                      '0';

  -- ***EDIT*** Check that clk_sender is really your main clock signal
  clk_sender   <= tbclock_sender;
  clk_receiver <= tbclock_receiver;

  stimuli : process is
  begin

    -- Reset generation
    -- ***EDIT*** Check that reset_sender is really your reset signal
    reset_sender   <= '1';
    reset_receiver <= '1';

    wait for 100 ns;

    reset_sender   <= '0';
    reset_receiver <= '0';

    wait for 100 ns;

    -- ***EDIT*** Add stimuli here
    wait for 100 * tbperiod_receiver;

    -- Stop the clock and hence terminate the simulation
    tbsimended <= '1';
    wait;

  end process stimuli;

end architecture tb;
