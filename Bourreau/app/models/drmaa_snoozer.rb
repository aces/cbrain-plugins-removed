
#
# CBRAIN Project
#
# DrmaaTask subclass
#
# Original author: Pierre Rioux
#
# $Id$
#

#A dummy task (subclass of DrmaaTask) that simply sleeps for a few seconds.
class DrmaaSnoozer < DrmaaTask

  Revision_info="$Id$"

  #See DrmaaTask.
  def setup
    io = File.new("testsetup.txt","w")
    io.puts "Snoozing\n"
    io.close
    true
  end

  #See DrmaaTask.
  def drmaa_commands
    params  = self.params
    howlong = params[:howlong] || 20
    [
      "pwd",
      "env",
      "cat testsetup.txt",
      "ls /does/not/exist",
      "sleep #{howlong}"
    ]
  end

  #See DrmaaTask.
  def save_results
    system("tar -cpf /tmp/snoozer#{self.object_id}.tar .")
    true
  end

end

