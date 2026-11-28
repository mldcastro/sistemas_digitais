library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity fir is
  port (
    clk   : in    std_logic;
    reset : in    std_logic;

    coef_in   : in    std_logic_vector(7 downto 0);
    coef_addr : in    std_logic_vector(2 downto 0);
    coef_we   : in    std_logic_vector(0 downto 0); -- To match BRAM standard

    data_in    : in    std_logic_vector(7 downto 0);
    data_valid : in    std_logic;

    data_ready : out   std_logic;
    data_out   : out   std_logic_vector(18 downto 0);
    out_valid  : out   std_logic
  );
end entity fir;

architecture rtl of fir is

  component memory is
    port (
      clka  : in    std_logic;
      wea   : in    std_logic_vector(0 downto 0);
      addra : in    std_logic_vector(2 downto 0);
      dina  : in    std_logic_vector(7 downto 0);
      douta : out   std_logic_vector(7 downto 0)
    );
  end component memory;

  type t_coef_reading_state is (
    reading_coef_start,
    reading_coef_0,
    reading_coef_1,
    reading_coef_2,
    reading_coef_3,
    reading_coef_4,
    reading_coef_5,
    reading_coef_6,
    reading_coef_7,
    reading_coef_done
  );

  signal coef_reading_state : t_coef_reading_state;

  signal coef : std_logic_vector(7 downto 0);

  signal coef_0 : std_logic_vector(7 downto 0);
  signal coef_1 : std_logic_vector(7 downto 0);
  signal coef_2 : std_logic_vector(7 downto 0);
  signal coef_3 : std_logic_vector(7 downto 0);
  signal coef_4 : std_logic_vector(7 downto 0);
  signal coef_5 : std_logic_vector(7 downto 0);
  signal coef_6 : std_logic_vector(7 downto 0);
  signal coef_7 : std_logic_vector(7 downto 0);

  signal target_address : std_logic_vector(2 downto 0);
  signal address        : std_logic_vector( 2 downto 0);

  signal is_ready_to_sample : std_logic;

begin

  --------------------------------------------------
  -- BRAM
  --------------------------------------------------

  target_address <= address when coef_we = "0" else
                    coef_addr;

  memory_inst : component memory
    port map (
      clka  => clk,
      wea   => coef_we,
      addra => target_address,
      dina  => coef_in,
      douta => coef
    );

  ---------------------------------------------------
  -- IS READY TO SAMPLE?
  ---------------------------------------------------

  is_ready_to_sample <= '1' when coef_we = "0" else
                        '0';
  data_ready         <= is_ready_to_sample;

  ---------------------------------------------------
  -- READ COEFFICIENTS
  ---------------------------------------------------

  -- Address logic is combinational, because, otherwise,
  -- it would take one cycle to update the address.
  with coef_reading_state select address <=
    "000" when reading_coef_start,
    "001" when reading_coef_0,
    "010" when reading_coef_1,
    "011" when reading_coef_2,
    "100" when reading_coef_3,
    "101" when reading_coef_4,
    "110" when reading_coef_5,
    "111" when reading_coef_6,
    "111" when others;

  read_coef_proc : process (clk, reset) is
  begin

    if (reset = '1') then
      coef_0 <= "00000000";
      coef_1 <= "00000000";
      coef_2 <= "00000000";
      coef_3 <= "00000000";
      coef_4 <= "00000000";
      coef_5 <= "00000000";
      coef_6 <= "00000000";
      coef_7 <= "00000000";

      coef_reading_state <= reading_coef_start;
    elsif (rising_edge(clk) and is_ready_to_sample = '1') then

      case coef_reading_state is

        when reading_coef_start =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_0;

        when reading_coef_0 =>

          coef_0 <= coef;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_1;

        when reading_coef_1 =>

          coef_0 <= coef_0;
          coef_1 <= coef;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_2;

        when reading_coef_2 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_3;

        when reading_coef_3 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_4;

        when reading_coef_4 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_5;

        when reading_coef_5 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_6;

        when reading_coef_6 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef;
          coef_7 <= coef_7;

          coef_reading_state <= reading_coef_7;

        when reading_coef_7 =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef;

          coef_reading_state <= reading_coef_done;

        when reading_coef_done =>

          coef_0 <= coef_0;
          coef_1 <= coef_1;
          coef_2 <= coef_2;
          coef_3 <= coef_3;
          coef_4 <= coef_4;
          coef_5 <= coef_5;
          coef_6 <= coef_6;
          coef_7 <= coef_7;

        when others =>

          null;

      end case;

    end if;

  end process read_coef_proc;

end architecture rtl;
