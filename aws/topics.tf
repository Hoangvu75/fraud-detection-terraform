resource "kafka_topic" "this" {
  for_each = {
    payments   = 2 # keyed by card
    card_1h    = 2 # keyed by card, so that the counts of one card stay in order
    complaints = 1
  }

  name               = each.key
  partitions         = each.value
  replication_factor = 1 # the emulator has one broker

  # Limited by size and not by age: the simulator reads the last message to know where to go on,
  # and after a long holiday an age limit would have deleted it.
  config = {
    "retention.ms"    = "-1"
    "retention.bytes" = "16777216"
    "segment.bytes"   = "2097152"
  }

  depends_on = [aws_msk_cluster.payments]
}
