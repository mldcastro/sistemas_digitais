library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity handshake is
  port (
    clk_sender     : in    std_logic;
    reset_sender   : in    std_logic;
    clk_receiver   : in    std_logic;
    reset_receiver : in    std_logic;

    bus_data_out : out   std_logic_vector(7 downto 0)
  );
end entity handshake;

architecture rtl of handshake is

  type t_sender_state is (sender_idle, raise_req, sender_done);

  type t_receiver_state is (receiver_idle, read_bus, raise_ack, receiver_done);

  signal sender_state   : t_sender_state;
  signal receiver_state : t_receiver_state;

  signal request     : std_logic;
  signal acknowledge : std_logic;

  signal bus_data     : std_logic_vector(7 downto 0);
  signal receiver_reg : std_logic_vector(7 downto 0);

begin

  bus_data_out <= bus_data;

  sender_proc : process (clk_sender, reset_sender) is
  begin

    if (reset_sender = '1') then
      request      <= '0';
      bus_data     <= "00001111";
      sender_state <= sender_idle;
    elsif rising_edge(clk_sender) then

      case sender_state is

        when sender_idle =>

          request  <= '0';
          bus_data <= "00001111";

          if (acknowledge = '0') then
            sender_state <= raise_req;
          end if;

        when raise_req =>

          request  <= '1';
          bus_data <= bus_data;

          if (acknowledge = '1') then
            sender_state <= sender_done;
          end if;

        when sender_done =>

          request <= '0';

        when others =>

          null;

      end case;

    end if;

  end process sender_proc;

  receiver_proc : process (clk_receiver, reset_receiver) is
  begin

    if (reset_receiver = '1') then
      receiver_reg   <= "00000000";
      acknowledge    <= '0';
      receiver_state <= receiver_idle;
    elsif rising_edge(clk_receiver) then

      case receiver_state is

        when receiver_idle =>

          acknowledge  <= '0';
          receiver_reg <= "00000000";

          if (request = '1') then
            receiver_state <= read_bus;
          end if;

        when read_bus =>

          acknowledge    <= '0';
          receiver_reg   <= bus_data;
          receiver_state <= raise_ack;

        when raise_ack =>

          acknowledge  <= '1';
          receiver_reg <= receiver_reg;

          if (request = '0') then
            receiver_state <= receiver_done;
          end if;

        when receiver_done =>

          acknowledge  <= '0';
          receiver_reg <= receiver_reg;

        when others =>

          null;

      end case;

    end if;

  end process receiver_proc;

end architecture rtl;
