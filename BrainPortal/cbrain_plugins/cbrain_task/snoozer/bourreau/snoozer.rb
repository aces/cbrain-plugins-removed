
#
# CBRAIN Project
#
# CbrainTask subclass
#
# Original author: Pierre Rioux
#
# $Id$
#

#A dummy task (subclass of ClusterTask) that simply sleeps for a few seconds.
class CbrainTask::Snoozer < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__]

  def setup #:nodoc:
    io = File.new("testsetup.txt","w")
    io.puts "Hello #{self.bname_tid}\n"
    io.close
    true
  end

  def cluster_commands #:nodoc:
    params  = self.params
    howlong = params[:howlong]
    howlong = 2000 if howlong.blank? || howlong.to_i <= 0 || howlong.to_i > 2000
    [
      "pwd",
      "env",
      "cat testsetup.txt",
      "ls /does/not/exist",
      "sleep #{howlong.to_i}"
    ]
  end

  def save_results #:nodoc:
    self.addlog("There are no results to save in this dummy task.")
    true
  end

end

