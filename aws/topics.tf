resource "kafka_topic" "this" {
  for_each = {
    payments      = { partitions = 2 } # keyed by card
    card_1h       = { partitions = 2 } # keyed by card, so that the counts of one card stay in order
    complaints    = { partitions = 1 }
    confirmations = { partitions = 2 }
    # A complaint comes up to 30 days after the payment, and the simulator then looks here whether
    # the payment was stopped. About 5 MB a day, so this keeps about 50 days.
    decisions = { partitions = 2, megabytes = 128 }
  }

  name               = each.key
  partitions         = each.value.partitions
  replication_factor = 1 # the emulator has one broker

  # Limited by size and not by age: the simulator reads the last message to know where to go on,
  # and after a long holiday an age limit would have deleted it.
  config = {
    "retention.ms"    = "-1"
    "retention.bytes" = tostring(try(each.value.megabytes, 16) * 1024 * 1024)
    "segment.bytes"   = "2097152"
  }

  depends_on = [aws_msk_cluster.payments]
}
