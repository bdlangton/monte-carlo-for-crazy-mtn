#!/usr/bin/env ruby

require './monte_carlo.rb'

if ARGV.length >= 1
  year = ARGV[0].to_i
else
  puts "Enter year (default: current year + 1)"
  year = $stdin.gets.chomp.to_i
end

current_year = Time.now.year
year = current_year + 1 if year.zero? || year > current_year
year = 2027 if year < 2027

if ARGV.length >= 2
  simulations = ARGV[1].to_i
else
  puts "Enter number of simulations (default: 1_000, max: 100_000)"
  simulations = $stdin.gets.chomp.to_i
end

simulations = 1000 if simulations.zero? || simulations > 100_000
simulations = 1 if simulations <= 0

start = Time.now.to_i

begin
  all_board_picks_used = MonteCarlo.new(year, simulations)
  no_board_picks_used = MonteCarlo.new(year, simulations, board_picks_used: 0)
rescue StandardError => e
  puts e.message
  return
end

[all_board_picks_used, no_board_picks_used].each do |mc|
  mc.run_simulations
  mc.calculate_odds

  puts "\nAverage selections"
  pp mc.averages

  puts "\nSelected totals"
  pp mc.print_selected_entrants

  puts "\nOdds"
  pp mc.odds
end

finish = Time.now.to_i

puts "\nOdds range (all board picks used to none used)"
all_board_picks_used.odds.each do |group, odds|
  puts "#{group}: #{odds}% - #{no_board_picks_used.odds[group]}%"
end

puts "\nSeconds taken: #{finish - start}"
