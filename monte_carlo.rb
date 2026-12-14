require 'json'

class MonteCarlo
  DIVISIONS = ["veteran", "never"].freeze

  attr_reader :entrants
  attr_reader :selected_entrants
  attr_reader :averages
  attr_reader :odds
  attr_reader :board_picks

  def initialize(year = 2027, simulations = 1000, board_picks_used: nil)
    @year = year.to_i
    @simulations = simulations.to_i

    json_data = JSON.parse(File.read("years/#{@year}.json"))

    @entrants = json_data["entrants"]
    division_spots = DIVISIONS.to_h { |division| [division, json_data["#{division}_spots"]] }
    @board_picks = board_picks_used || json_data["board_picks"].to_i
    @spots = lottery_spots(division_spots, @board_picks)

    # Stores sum of all selected entrants for all simulations
    @selected_entrants = new_entrants_list
  end

  def run_simulations
    print_entrant_data

    @simulations.times do
      DIVISIONS.each do |division|
        draw(division).each { |group| @selected_entrants[group] += 1 }
      end
    end
  end

  def calculate_odds
    calculate_averages

    @odds = @entrants.to_h do |group, count|
      [group, (100 * @averages[group] / count).round(2)]
    end
  end

  # Total number of entrants selected from each division
  # Can be used for verifying that the selection process is working correctly
  def print_selected_entrants
    DIVISIONS.to_h do |division|
      [division, @selected_entrants.select { |group, _| division_of(group) == division }.values.sum]
    end
  end

  private

  # Board picks come out of the division spots. Which division they come from
  # is unknown up front, so assume they split proportionally to division size.
  def lottery_spots(division_spots, board_picks)
    veteran_board_picks = (board_picks * division_spots["veteran"].to_f / division_spots.values.sum).round
    {
      "veteran" => division_spots["veteran"] - veteran_board_picks,
      "never" => division_spots["never"] - (board_picks - veteran_board_picks),
    }
  end

  def print_entrant_data
    puts "\nRunning #{@simulations} simulations for #{@year} with #{@board_picks} board picks used"
    puts "\nEntrant Data"
    DIVISIONS.each do |division|
      groups = groups_in(division)
      puts "#{groups.values.sum} #{division}s with #{total_tickets(groups)} tickets for #{@spots[division]} spots"
    end
  end

  # Weighted sampling without replacement (Efraimidis-Spirakis): each entrant
  # gets key rand^(1/tickets) and the highest keys win. Equivalent to drawing
  # tickets one at a time and discarding a winner's remaining tickets.
  def draw(division)
    entrant_pool(division)
      .max_by(@spots[division]) { |_, tickets| rand**(1.0 / tickets) }
      .map(&:first)
  end

  def entrant_pool(division)
    @entrant_pools ||= {}
    @entrant_pools[division] ||= groups_in(division).flat_map do |group, count|
      Array.new(count) { [group, tickets_for(group)] }
    end
  end

  def groups_in(division)
    @entrants.select { |group, _| division_of(group) == division }
  end

  def total_tickets(groups)
    groups.sum { |group, count| count * tickets_for(group) }
  end

  # Entrant groups are keyed "<division> <tickets>", e.g. "never 4"
  def division_of(group)
    group.split(" ").first
  end

  def tickets_for(group)
    group.split(" ").last.to_i
  end

  def calculate_averages
    @averages = @selected_entrants.transform_values { |count| count.to_f / @simulations }
  end

  def new_entrants_list
    @entrants.transform_values { 0 }
  end
end
